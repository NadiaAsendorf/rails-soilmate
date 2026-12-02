require "rails_helper"

RSpec.describe SpaceOverview do
  let(:today) { Date.new(2026, 5, 20) }
  let(:space) { create(:space, area_m2: 6, sun_hours_per_day: 6) }
  let(:plan) { create(:plan, space: space) }
  let(:tomato) { create(:crop, name: "Tomato", sun_hours_min: 6) }

  subject(:overview) { described_class.new(space, plan, today: today).call }

  before do
    create(:planting, plan: plan, crop: tomato, area_m2: 1.5, container: "pot",
                      planted_on: today - 30, expected_harvest_on: today + 30)
    create(:planting, plan: plan, crop: tomato, area_m2: 1.5, container: "pot",
                      planted_on: today - 10, expected_harvest_on: today - 1)
  end

  it "adds up the planted area as a share of the space" do
    expect(overview).to include(planted_m2: 3.0, planted_percent: 50)
  end

  it "groups plantings by container" do
    expect(overview[:containers]).to eq([["Pot", 2]])
  end

  it "shows growth from planting day to expected harvest" do
    expect(overview[:crops].map { |crop| crop[:percent] }).to eq([50, 100])
    expect(overview[:crops].map { |crop| crop[:days_left] }).to eq([30, 0])
    expect(overview[:ready_count]).to eq(1)
  end

  it "flags when a crop needs more sun than the space gets" do
    create(:planting, plan: plan, crop: create(:crop, name: "Melon", sun_hours_min: 8))

    expect(overview[:light_ok]).to be(false)
  end

  it "lists the next pending tasks, soonest first" do
    later = create(:task, plan: plan, title: "Feed", due_on: today + 3)
    sooner = create(:task, plan: plan, title: "Water", due_on: today)
    create(:task, plan: plan, title: "Done", due_on: today, status: "done")
    create(:task, plan: plan, title: "Overdue", due_on: today - 2)

    expect(overview[:upcoming_tasks]).to eq([sooner, later])
  end

  it "works without a plan" do
    empty = described_class.new(space, nil, today: today).call

    expect(empty).to include(planted_m2: 0, planted_percent: 0, crops: [])
  end
end
