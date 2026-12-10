require "rails_helper"

# The Impact screen's monthly chart: every harvest of the gardener's plans (all spaces, earlier seasons
# too), so months picked in an archived plan or another space never look empty
RSpec.describe ImpactReport do
  let(:today) { Date.new(2026, 12, 10) }
  let(:user) { create(:user) }
  let(:space) { create(:space, user: user) }
  let(:plan) { create(:plan, space: space) }
  let(:planting) { create(:planting, plan: plan) }

  def report(plans = Plan.where(space: user.spaces))
    described_class.new(plans, today: today).call
  end

  it "charts the last 6 months, oldest first, this month last" do
    bars = report[:monthly_bars]

    expect(bars.map { |bar| bar[:label] }).to eq(%w[Jul Aug Sep Oct Nov Dec])
    expect(bars.last[:current]).to be(true)
  end

  it "counts the harvests of earlier seasons and of every space" do
    old_plan = create(:plan, space: space, status: "archived")
    other_plan = create(:plan, space: create(:space, user: user))
    create(:harvest, planting: create(:planting, plan: old_plan), harvested_on: Date.new(2026, 8, 5), weight_g: 900)
    create(:harvest, planting: create(:planting, plan: other_plan), harvested_on: Date.new(2026, 12, 2), weight_g: 300)
    create(:harvest, planting: planting, harvested_on: Date.new(2026, 12, 8), weight_g: 200)

    grams = report[:monthly_bars].to_h { |bar| [bar[:label], bar[:grams]] }

    expect(grams).to include("Aug" => 900, "Dec" => 500)
    expect(report[:harvested_g]).to eq(1400)
  end

  it "compares this month with last month, or says nothing when last month had no harvest" do
    expect(report[:month_change_percent]).to be_nil

    create(:harvest, planting: planting, harvested_on: Date.new(2026, 11, 20), weight_g: 400)
    create(:harvest, planting: planting, harvested_on: Date.new(2026, 12, 3), weight_g: 600)

    expect(report[:month_change_percent]).to eq(50)
  end

  it "makes the best month's bar full height and gives empty months a small stub" do
    create(:harvest, planting: planting, harvested_on: Date.new(2026, 12, 3), weight_g: 1000)
    create(:harvest, planting: planting, harvested_on: Date.new(2026, 10, 3), weight_g: 500)

    bars = report[:monthly_bars]

    expect(bars.last).to include(label: "Dec", grams: 1000, height: 100, current: true)
    expect(bars[-3]).to include(label: "Oct", grams: 500, height: 50, current: false)
    expect(bars[-2]).to include(label: "Nov", grams: 0, height: 8) # a small stub, so empty months still show
  end

  it "lists the most recent harvests first" do
    create(:harvest, planting: planting, harvested_on: Date.new(2026, 12, 1), weight_g: 400)
    create(:harvest, planting: planting, harvested_on: Date.new(2026, 12, 9), weight_g: 600)
    create(:harvest, planting: planting, harvested_on: Date.new(2026, 10, 1), weight_g: 1000)

    expect(report[:recent_harvests].map(&:weight_g)).to eq([600, 400, 1000])
  end

  it "leaves out other gardeners' harvests" do
    create(:harvest, planting: create(:planting), harvested_on: Date.new(2026, 12, 1), weight_g: 700)
    plan

    expect(report[:harvested_g]).to eq(0)
  end
end
