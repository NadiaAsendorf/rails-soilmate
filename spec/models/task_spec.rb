require "rails_helper"

RSpec.describe Task, type: :model do
  it "has a valid factory" do
    expect(build(:task)).to be_valid
  end

  describe "associations" do
    it { should belong_to(:plan) }
    it { should belong_to(:planting).optional }
    it { should have_many(:guide_steps).dependent(:destroy) }
  end

  describe "enums" do
    it do
      should define_enum_for(:status)
        .with_values(pending: "pending", done: "done", skipped: "skipped")
        .backed_by_column_of_type(:string)
        .with_default("pending")
        .validating
    end

    it do
      should define_enum_for(:kind)
        .with_values(care: "care", watering: "watering", maintenance: "maintenance",
                     weather_alert: "weather_alert")
        .backed_by_column_of_type(:string)
        .with_default("care")
        .validating
    end

    it do
      should define_enum_for(:priority)
        .with_values(normal: "normal", important: "important")
        .backed_by_column_of_type(:string)
        .with_default("normal")
        .validating
    end

    it do
      should define_enum_for(:time_of_day)
        .with_values(morning: "morning", afternoon: "afternoon", evening: "evening", anytime: "anytime")
        .backed_by_column_of_type(:string)
        .validating(allowing_nil: true)
    end
  end

  describe "validations" do
    it { should validate_presence_of(:title) }
    it { should validate_presence_of(:due_on) }
    it { should validate_numericality_of(:duration_min).only_integer.is_greater_than(0).allow_nil }
  end

  it "can exist without a planting (e.g. a strong wind alert for the whole balcony)" do
    task = build(:task, planting: nil, kind: "weather_alert")

    expect(task).to be_valid
  end

  it "returns its guide steps in order" do
    task = create(:task)
    step_two = create(:guide_step, task: task, position: 2)
    step_one = create(:guide_step, task: task, position: 1)

    expect(task.guide_steps).to eq([step_one, step_two])
  end

  # Missed = still pending from the last week. Waterings and weather alerts only matter on their
  # own day (today's watering replaces yesterday's), so they never count as missed.
  # Picking tasks get the orange scissors (TasksHelper#task_kind)
  describe "#harvest?" do
    it "is true for a task about picking the crop" do
      expect(build(:task, title: "Is your basil ready to pick?")).to be_harvest
      expect(build(:task, title: "Harvest a handful of microgreens")).to be_harvest
    end

    it "is false for other care" do
      expect(build(:task, title: "Water the basil")).not_to be_harvest
    end
  end

  # The first task of a plan: buy the seeds and supplies (StartTasks)
  describe "#supplies?" do
    it "is true for the task to get the seeds and supplies" do
      expect(build(:task, planting: nil, title: Task::SUPPLIES_TITLE)).to be_supplies
      expect(build(:task, planting: nil, title: "Tidy the balcony")).not_to be_supplies
    end
  end

  describe ".missed" do
    let(:today) { Date.new(2026, 5, 20) }

    it "has the pending tasks of the last 7 days, newest first" do
      older = create(:task, due_on: today - 7)
      yesterday = create(:task, due_on: today - 1)

      expect(described_class.missed(today)).to eq([yesterday, older])
    end

    it "leaves out done, skipped, today's and very old tasks" do
      create(:task, due_on: today - 1, status: "done")
      create(:task, due_on: today - 1, status: "skipped")
      create(:task, due_on: today)
      create(:task, due_on: today - 8)

      expect(described_class.missed(today)).to be_empty
    end

    it "leaves out waterings and weather alerts, which only matter on their day" do
      create(:task, due_on: today - 1, kind: "watering")
      create(:task, due_on: today - 1, kind: "weather_alert")

      expect(described_class.missed(today)).to be_empty
    end
  end
end
