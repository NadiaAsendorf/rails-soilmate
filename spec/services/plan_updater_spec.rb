require "rails_helper"

# "Change my plan": approving a changed proposal updates the active plan instead of starting over,
# so the crops already growing keep their stage, tasks and harvests.
RSpec.describe PlanUpdater do
  include ActiveJob::TestHelper

  let(:april) { Date.new(2027, 4, 10) }
  let(:space) { create(:space, area_m2: 6) }
  let(:tomato) { create(:crop, name: "Tomato", days_to_harvest: 80, yield_g_per_m2: 4000) }
  let(:basil) { create(:crop, name: "Basil", days_to_harvest: 60, yield_g_per_m2: 1000) }
  let(:cucumber) { create(:crop, name: "Cucumber", days_to_harvest: 60, yield_g_per_m2: 3000) }
  let(:plan) do
    PlanBuilder.new(space, today: april - 20).call(
      title: "Sunny herbs", summary: "Tomato and basil.",
      plantings: [{ crop: tomato, area_m2: 4 }, { crop: basil, area_m2: 2 }]
    )
  end
  let(:tomato_planting) { plan.plantings.find_by(crop: tomato) }
  let(:basil_planting) { plan.plantings.find_by(crop: basil) }

  def update_plan(plantings, title: "Sunny herbs and cucumber", summary: "Now with cucumber.")
    described_class.new(plan, today: april).call(title: title, summary: summary, plantings: plantings)
  end

  before { tomato_planting.update!(stage: "fruiting") }

  it "keeps the same plan and updates its title and summary" do
    expect { update_plan([{ crop: tomato, area_m2: 4 }]) }.not_to change(Plan, :count)

    expect(plan.reload).to have_attributes(title: "Sunny herbs and cucumber", summary: "Now with cucumber.")
    expect(plan).to be_active
  end

  it "adds a new crop, with its own first tasks, and leaves the growing crops as they are" do
    update_plan([{ crop: tomato, area_m2: 2 }, { crop: basil, area_m2: 2 }, { crop: cucumber, area_m2: 2 }])

    crop_names = plan.plantings.reload.map { |planting| planting.crop.name }
    expect(crop_names).to contain_exactly("Tomato", "Basil", "Cucumber")
    expect(tomato_planting.reload).to have_attributes(stage: "fruiting", area_m2: 2, planted_on: april - 20)
    expect(plan.plantings.find_by(crop: cucumber)).to have_attributes(planted_on: april,
                                                                      expected_harvest_on: april + 60)
    expect(plan.tasks.where(due_on: april).pluck(:title))
      .to contain_exactly("Get your seeds and supplies", "Sow the cucumber")
  end

  it "plans the care in the background for the new crop only" do
    update_plan([{ crop: tomato, area_m2: 4 }, { crop: cucumber, area_m2: 2 }])

    cucumber_planting = plan.plantings.find_by(crop: cucumber)
    expect(CareTaskPlanJob).to have_been_enqueued.with(plan, april, [cucumber_planting.id])
  end

  it "adds no tasks when no crop is new" do
    expect { update_plan([{ crop: tomato, area_m2: 3 }, { crop: basil, area_m2: 3 }]) }
      .not_to change(Task, :count)
    expect(CareTaskPlanJob).not_to have_been_enqueued.with(plan, april, anything)
  end

  it "removes a crop that was taken out, with its open tasks" do
    update_plan([{ crop: tomato, area_m2: 4 }])

    expect(plan.plantings.reload.map(&:crop)).to eq([tomato])
    expect(plan.tasks.reload.map(&:planting_id).compact.uniq).to eq([tomato_planting.id])
  end

  it "keeps a taken-out crop that was already picked, as done, so its harvests stay in Impact" do
    create(:harvest, planting: basil_planting, weight_g: 200)
    create(:task, plan: plan, planting: basil_planting, due_on: april - 1, status: "done")

    update_plan([{ crop: tomato, area_m2: 4 }])

    expect(basil_planting.reload).to be_done
    expect(basil_planting.harvests.count).to eq(1)
    expect(basil_planting.tasks.pluck(:status)).to eq(["done"]) # the open ones are gone
  end

  it "recalculates the expected harvest" do
    update_plan([{ crop: tomato, area_m2: 4 }, { crop: basil, area_m2: 1 }, { crop: cucumber, area_m2: 1 }])

    expect(plan.reload.estimated_harvest_g).to eq((4 * 4000) + (1 * 1000) + (1 * 3000))
  end
end
