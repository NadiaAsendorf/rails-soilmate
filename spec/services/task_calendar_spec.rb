require "rails_helper"

RSpec.describe TaskCalendar do
  let(:plan) { create(:plan) }
  let(:today) { Date.new(2026, 12, 3) } # a Thursday

  subject(:weeks) { described_class.new(plan, from: today).call[:weeks] }

  it "covers the next 3 months in weeks from Monday to Sunday" do
    expect(weeks.first).to include(starts_on: Date.new(2026, 11, 30), ends_on: Date.new(2026, 12, 6))
    expect(weeks.last[:starts_on]).to be <= today + 3.months
    expect(weeks.last[:ends_on]).to be >= today + 3.months
    expect(weeks.size).to eq(14)
  end

  it "puts each task on its day, leaving out skipped tasks and days before the start" do
    sow = create(:task, plan: plan, due_on: today + 1, duration_min: 10)
    water = create(:task, plan: plan, due_on: today + 1, duration_min: 5, kind: "watering")
    create(:task, plan: plan, due_on: today + 1, status: "skipped")
    create(:task, plan: plan, due_on: today - 1)

    first_week = weeks.first

    expect(first_week[:days]).to eq([{ date: today + 1, tasks: [sow, water], ready: [] }])
    expect(first_week).to include(task_count: 2, minutes: 15)
  end

  it "keeps done tasks, so the week shows what's already ticked" do
    done = create(:task, plan: plan, due_on: today, status: "done")

    expect(weeks.first[:days].first[:tasks]).to eq([done])
  end

  it "marks when a crop should be ready to pick" do
    cress = create(:planting, plan: plan, expected_harvest_on: today + 10)
    create(:planting, plan: plan, expected_harvest_on: today + 10, stage: "done")
    create(:planting, plan: plan, expected_harvest_on: today - 5)

    second_week = weeks.second

    expect(second_week[:milestones]).to eq([{ date: today + 10, planting: cress }])
    expect(weeks.first[:milestones]).to be_empty
  end

  # The calendar marks the day itself (a orange scissors), even a day without care tasks
  it "lists the crops ready to pick on their day" do
    cress = create(:planting, plan: plan, expected_harvest_on: today + 10)

    day = weeks.second[:days].find { |entry| entry[:date] == today + 10 }

    expect(day).to eq({ date: today + 10, tasks: [], ready: [cress] })
  end

  it "covers the active plans of several spaces" do
    other = create(:plan, space: create(:space, user: plan.space.user))
    task = create(:task, plan: other, due_on: today + 2)

    weeks = described_class.new([plan, other], from: today).call[:weeks]

    expect(weeks.first[:days].first[:tasks]).to eq([task])
  end

  it "says until when care tasks are planned" do
    create(:task, plan: plan, due_on: today + 20)

    expect(described_class.new(plan, from: today).call[:planned_until]).to eq(today + 20)
  end
end
