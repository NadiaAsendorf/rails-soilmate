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

  # Weather alerts are notifications (the bell), not today's care
  it "leaves weather alerts out of today's tasks and counts" do
    water = create(:task, plan: plan, due_on: today, kind: "watering")
    create(:task, plan: plan, due_on: today, kind: "weather_alert")

    expect(overview[:tasks]).to eq([water])
    expect(overview[:total_count]).to eq(1)
  end

  # A crop's tasks side by side (Basil's watering next to its pinching), tasks without a crop last
  it "orders today's tasks by crop" do
    basil = create(:planting, plan: plan, crop: create(:crop, name: "Basil"), variety: nil)
    tomato = create(:planting, plan: plan, crop: create(:crop, name: "Tomato"), variety: nil)
    water_tomato = create(:task, plan: plan, planting: tomato, due_on: today)
    tidy = create(:task, plan: plan, planting: nil, due_on: today)
    water_basil = create(:task, plan: plan, planting: basil, due_on: today)
    pinch_basil = create(:task, plan: plan, planting: basil, due_on: today)

    expect(overview[:tasks]).to eq([water_basil, pinch_basil, water_tomato, tidy])
  end

  # Nothing grows without them: buying the seeds and supplies comes before every crop
  it "puts the supplies task first" do
    basil = create(:planting, plan: plan, crop: create(:crop, name: "Basil"), variety: nil)
    sow = create(:task, plan: plan, planting: basil, due_on: today)
    supplies = create(:task, plan: plan, planting: nil, title: Task::SUPPLIES_TITLE, due_on: today)

    expect(overview[:tasks]).to eq([supplies, sow])
  end

  it "adds up the minutes still to do today" do
    create(:task, plan: plan, due_on: today, duration_min: 5, status: "done")
    create(:task, plan: plan, due_on: today, duration_min: 10)
    create(:task, plan: plan, due_on: today, duration_min: nil)

    expect(overview[:minutes_left]).to eq(10)
  end

  it "lists the missed tasks so they can still be done or skipped" do
    sow = create(:task, plan: plan, due_on: today - 2, title: "Sow the radishes")
    create(:task, plan: plan, due_on: today - 1, kind: "watering")

    expect(overview[:missed_tasks]).to eq([sow])
  end

  # Every space's active plan on one screen, grouped by space, so nothing hides behind a switch
  describe "several spaces" do
    let(:balcony) { create(:space, name: "Balcony") }
    let(:rooftop) { create(:space, user: balcony.user, name: "Rooftop") }
    let(:balcony_plan) { create(:plan, space: balcony) }
    let(:rooftop_plan) { create(:plan, space: rooftop) }

    subject(:overview) { described_class.new([balcony_plan, rooftop_plan], today: today).call }

    it "groups today's tasks by space and counts them all together" do
      water = create(:task, plan: balcony_plan, due_on: today, status: "done")
      sow = create(:task, plan: rooftop_plan, due_on: today)
      create(:task, plan: rooftop_plan, due_on: today, status: "pending")

      expect(overview).to include(done_count: 1, total_count: 3, remaining_count: 2)
      expect(overview[:groups].map { |group| group[:space] }).to eq([balcony, rooftop])
      expect(overview[:groups].first).to include(tasks: [water], remaining_count: 0)
      expect(overview[:groups].last[:tasks]).to include(sow)
    end

    # One card per crop on Today: a space's tasks for the same crop together, a task without a crop on its own
    it "puts each space's tasks for the same crop together" do
      garlic = create(:planting, plan: balcony_plan, crop: create(:crop, name: "Garlic"), variety: nil)
      water = create(:task, plan: balcony_plan, planting: garlic, due_on: today)
      mulch = create(:task, plan: balcony_plan, planting: garlic, due_on: today)
      tidy = create(:task, plan: balcony_plan, planting: nil, due_on: today)
      sweep = create(:task, plan: balcony_plan, planting: nil, due_on: today)

      expect(overview[:groups].first[:crops]).to eq([[water, mulch], [tidy], [sweep]])
    end

    it "leaves out a space with nothing to do today" do
      create(:task, plan: rooftop_plan, due_on: today)

      expect(overview[:groups].map { |group| group[:space] }).to eq([rooftop])
    end

    it "adds up the projected harvest of all plans" do
      balcony_plan.update!(estimated_harvest_g: 1000)
      rooftop_plan.update!(estimated_harvest_g: 500)

      expect(overview[:estimated_harvest_g]).to eq(1500)
    end
  end

  # Away mode: the trip's days are paused, so their tasks never count as missed
  it "doesn't count tasks from days the gardener was away as missed" do
    plan.space.user.update!(away_from: today - 3, away_until: today - 1)
    create(:task, plan: plan, due_on: today - 2, title: "Sow the radishes")
    before_trip = create(:task, plan: plan, due_on: today - 4, title: "Feed the tomatoes")

    overview = described_class.new(plan, today: today, away: plan.space.user.away_dates).call

    expect(overview[:missed_tasks]).to eq([before_trip])
  end
end
