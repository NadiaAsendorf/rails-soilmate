require "rails_helper"

RSpec.describe PlanBuilder do
  include ActiveJob::TestHelper

  let(:april) { Date.new(2027, 4, 10) }
  let(:space) { create(:space, area_m2: 6) }
  let(:tomato) { create(:crop, name: "Tomato", days_to_harvest: 80, yield_g_per_m2: 4000) }
  let(:basil) { create(:crop, name: "Basil", days_to_harvest: 60, yield_g_per_m2: 1000) }

  subject(:plan) do
    described_class.new(space, today: april).call(
      title: "Sunny herbs", summary: "Tomato and basil, great together.",
      plantings: [{ crop: tomato, area_m2: 4 }, { crop: basil, area_m2: 2 }]
    )
  end

  it "saves the plan with its title and summary" do
    expect(plan).to be_persisted
    expect(plan).to have_attributes(space: space, title: "Sunny herbs", starts_on: april,
                                    summary: "Tomato and basil, great together.")
  end

  it "plants each crop on its own area" do
    expect(plan.plantings.map { |planting| [planting.crop, planting.area_m2] }).to eq([[tomato, 4], [basil, 2]])
    expect(plan.plantings.find_by(crop: tomato).expected_harvest_on).to eq(april + 80)
  end

  # Day 1 is ready at once; the weeks of care can take the AI half a minute, longer than Heroku
  # lets a page load, so a background job plans them (CareTaskPlanJob)
  it "saves the first day's tasks right away and plans the care in the background" do
    expect { plan }.to have_enqueued_job(CareTaskPlanJob)

    expect(plan.tasks.where(due_on: april).pluck(:title))
      .to contain_exactly("Get your seeds and supplies", "Sow the tomato", "Sow the basil")
    expect(plan.tasks.watering).to be_empty
  end

  it "plans the first weeks of care, with step-by-step guides (CareTaskPlanner)" do
    perform_enqueued_jobs { plan }

    first_day = plan.tasks.where(due_on: april).pluck(:title)
    expect(first_day).to contain_exactly("Get your seeds and supplies", "Sow the tomato", "Sow the basil")
    expect(plan.tasks.watering.count).to eq(2 * CareTaskRules::WATERING_DAYS.size)
    expect(plan.tasks.first.guide_steps).not_to be_empty
  end

  # Pea shoots, cress and microgreens grow in a couple of seed trays, never on 2 m²
  it "keeps tray crops to their largest sensible area" do
    pea_shoots = create(:crop, name: "Pea Shoots", max_area_m2: 0.25)

    plan = described_class.new(space, today: april).call(title: "Trays", summary: "",
                                                         plantings: [{ crop: pea_shoots, area_m2: 2 }])

    expect(plan.plantings.first.area_m2).to eq(0.25)
  end

  it "fills in the impact estimates" do
    # 4 m² × 4000 g + 2 m² × 1000 g
    expect(plan.estimated_harvest_g).to eq(18_000)
  end

  it "archives the space's previous active plan, so the new one is the active plan" do
    old_plan = create(:plan, space: space, title: "Last season")

    expect(plan).to be_active
    expect(old_plan.reload).to be_archived
  end

  it "leaves active plans of other spaces alone" do
    other_plan = create(:plan, space: create(:space, user: space.user))

    plan

    expect(other_plan.reload).to be_active
  end

  describe ".even_split" do
    it "shares the space area evenly between crops" do
      expect(described_class.even_split(space, [tomato, basil]))
        .to eq([{ crop: tomato, area_m2: 3.0 }, { crop: basil, area_m2: 3.0 }])
    end

    it "uses a typical size for the kind of space when the gardener gave none" do
      space.update!(area_m2: nil, kind: "balcony")

      expect(described_class.even_split(space, [tomato, basil]).map { |planting| planting[:area_m2] }).to eq([2.0, 2.0])
    end
  end
end
