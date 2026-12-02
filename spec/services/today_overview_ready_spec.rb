require "rails_helper"

RSpec.describe TodayOverview do
  let(:plan) { create(:plan) }

  it "lists the crops that are ready to pick" do
    ready = create(:planting, plan: plan, stage: "harvesting")
    due = create(:planting, plan: plan, stage: "growing", expected_harvest_on: Date.today - 1)
    create(:planting, plan: plan, stage: "growing", expected_harvest_on: Date.today + 10)
    create(:planting, plan: plan, stage: "done", expected_harvest_on: Date.today - 30)

    expect(described_class.new(plan).call[:ready_plantings]).to contain_exactly(ready, due)
  end
end
