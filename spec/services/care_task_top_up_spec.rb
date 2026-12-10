require "rails_helper"

# Care is planned three weeks at a time; this keeps the plan going until the crops are done
RSpec.describe CareTaskTopUp do
  let(:today) { Date.new(2027, 4, 10) }
  let(:plan) { create(:plan, space: create(:space)) }
  let(:basil) { create(:crop, name: "Basil") }

  before { create(:planting, plan: plan, crop: basil, planted_on: today - 30, expected_harvest_on: today + 40) }

  def top_up(on: today)
    described_class.new(plan, today: on, use_ai: false).call
  end

  it "plans the next weeks when less than a week of care is left, starting after the last task" do
    create(:task, plan: plan, due_on: today + 3)

    top_up

    expect(plan.tasks.minimum(:due_on)).to eq(today + 3)
    expect(plan.tasks.where("due_on > ?", today + 3).minimum(:due_on)).to eq(today + 4)
    expect(plan.tasks.maximum(:due_on)).to be > today + 20
  end

  it "does nothing while more than a week is still planned" do
    create(:task, plan: plan, due_on: today + 10)

    expect { top_up }.not_to change(Task, :count)
  end

  it "starts from today when the last task is in the past" do
    create(:task, plan: plan, due_on: today - 15)

    top_up

    expect(plan.tasks.where(due_on: today..).minimum(:due_on)).to eq(today)
  end

  # A crop without a planting date (e.g. added by Change my plan) counts as "planted today" for StartTasks:
  # the nightly top-up must still only add care, never another supplies or sowing task
  it "never adds the first day's tasks, also for a crop without a planting date" do
    create(:planting, plan: plan, crop: create(:crop, name: "Mint"), planted_on: nil)
    create(:task, plan: plan, due_on: today)

    top_up

    expect(plan.tasks.pluck(:title).grep(/Sow|Plant|supplies/)).to be_empty
  end

  it "doesn't add sowing tasks again" do
    create(:task, plan: plan, due_on: today)

    top_up

    expect(plan.tasks.pluck(:title).grep(/Sow|supplies/)).to be_empty
  end
end
