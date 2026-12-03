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

  it "stays on track after a missed watering (today's watering replaces it)" do
    create(:task, plan: plan, due_on: today - 1, kind: "watering")

    expect(overview[:on_track]).to be(true)
  end

  it "lists the missed tasks so they can still be done or skipped" do
    sow = create(:task, plan: plan, due_on: today - 2, title: "Sow the radishes")
    create(:task, plan: plan, due_on: today - 1, kind: "watering")

    expect(overview[:missed_tasks]).to eq([sow])
  end

  # The week ahead at the bottom of Today: what happens when
  it "gives the next 7 days with their tasks, empty days included" do
    tomorrow = create(:task, plan: plan, due_on: today + 1)
    create(:task, plan: plan, due_on: today + 1, status: "skipped")
    in_a_week = create(:task, plan: plan, due_on: today + 7)
    create(:task, plan: plan, due_on: today + 8)

    week = overview[:week]

    expect(week.map { |day| day[:date] }).to eq(((today + 1)..(today + 7)).to_a)
    expect(week.first[:tasks]).to eq([tomorrow])
    expect(week[1][:tasks]).to be_empty
    expect(week.last[:tasks]).to eq([in_a_week])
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
end
