require "rails_helper"

RSpec.describe ImpactReport do
  let(:today) { Date.new(2026, 5, 20) } # in May
  let(:plan) { create(:plan) }
  let(:planting) { create(:planting, plan: plan) }

  subject(:report) { described_class.new(plan, today: today).call }

  before do
    create(:harvest, planting: planting, harvested_on: today, weight_g: 600)        # May
    create(:harvest, planting: planting, harvested_on: today - 7, weight_g: 400)    # May
    create(:harvest, planting: planting, harvested_on: today - 60, weight_g: 1000)  # March
  end

  it "adds up everything harvested" do
    expect(report[:harvested_g]).to eq(2000)
  end

  it "builds six monthly bars ending with this month" do
    bars = report[:monthly_bars]

    expect(bars.map { |bar| bar[:label] }).to eq(%w[Dec Jan Feb Mar Apr May])
    expect(bars.last).to include(grams: 1000, height: 100, current: true)
    expect(bars[-3]).to include(label: "Mar", grams: 1000, current: false)
    expect(bars[-2]).to include(label: "Apr", grams: 0, height: 8) # a small stub, so empty months still show
  end

  it "has no comparison when last month had no harvest" do
    expect(report[:month_change_percent]).to be_nil
  end

  it "compares this month with last month" do
    create(:harvest, planting: planting, harvested_on: Date.new(2026, 4, 10), weight_g: 500)

    expect(report[:month_change_percent]).to eq(100) # 1000 g in May vs 500 g in April
  end

  it "lists the most recent harvests first" do
    expect(report[:recent_harvests].map(&:weight_g)).to eq([600, 400, 1000])
  end
end
