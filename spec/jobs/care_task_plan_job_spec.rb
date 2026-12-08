require "rails_helper"

RSpec.describe CareTaskPlanJob do
  let(:today) { Date.new(2027, 4, 10) }
  let(:plan) { create(:plan) }

  it "plans the weeks of care for a new plan, from its first day" do
    create(:planting, plan: plan, planted_on: today)
    planner = instance_double(CareTaskPlanner, care: nil)
    allow(CareTaskPlanner).to receive(:new).and_return(planner)

    described_class.perform_now(plan, today)

    expect(CareTaskPlanner).to have_received(:new).with(plan, today: today)
    expect(planner).to have_received(:care)
  end

  it "plans only the crops added to a running plan, when given" do
    old = create(:planting, plan: plan, planted_on: today - 20)
    added = create(:planting, plan: plan, planted_on: today)
    planner = instance_double(CareTaskPlanner, care: nil)
    allow(CareTaskPlanner).to receive(:new).and_return(planner)

    described_class.perform_now(plan, today, [added.id])

    expect(CareTaskPlanner).to have_received(:new).with(plan, today: today, plantings: [added])
    expect(old).to be_persisted
  end
end
