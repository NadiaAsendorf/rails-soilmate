require "rails_helper"

RSpec.describe ImpactReport do
  let(:today) { Date.new(2026, 5, 20) } # a Wednesday
  let(:plan) { create(:plan) }
  let(:planting) { create(:planting, plan: plan) }

  subject(:report) { described_class.new(plan, today: today).call }

  before do
    create(:harvest, planting: planting, harvested_on: today, weight_g: 600)
    create(:harvest, planting: planting, harvested_on: today - 7, weight_g: 400)
    create(:harvest, planting: planting, harvested_on: today - 60, weight_g: 1000)
  end

  it "adds up everything harvested" do
    expect(report[:harvested_g]).to eq(2000)
  end

  it "builds five weekly bars ending with this week" do
    bars = report[:weekly_bars]

    expect(bars.size).to eq(5)
    expect(bars.last).to include(label: "This Wk", grams: 600, height: 100, current: true)
    expect(bars[-2]).to include(grams: 400, height: 67, current: false)
  end

  it "compares this week with last week" do
    expect(report[:week_change_percent]).to eq(50)
  end

  it "lists the most recent harvests first" do
    expect(report[:recent_harvests].map(&:weight_g)).to eq([600, 400, 1000])
  end
end
