require "rails_helper"

RSpec.describe TodayOverview do
  let(:plan) { create(:plan) }
  let(:today) { Date.new(2026, 5, 20) }

  subject(:overview) { described_class.new(plan, today: today).call }

  it "counts today's done and remaining tasks, leaving out skipped ones" do
    create(:task, plan: plan, due_on: today, status: "done")
    create(:task, plan: plan, due_on: today, status: "pending")
    create(:task, plan: plan, due_on: today, status: "skipped")
    create(:task, plan: plan, due_on: today + 1)

    expect(overview).to include(done_count: 1, total_count: 2, remaining_count: 1, done_percent: 50)
    expect(overview[:tasks].size).to eq(2)
  end

  it "is on track when nothing from an earlier day is still pending" do
    create(:task, plan: plan, due_on: today - 1, status: "done")

    expect(overview[:on_track]).to be(true)
  end

  it "is not on track when an earlier task is still pending" do
    create(:task, plan: plan, due_on: today - 1, status: "pending")

    expect(overview[:on_track]).to be(false)
  end
end
