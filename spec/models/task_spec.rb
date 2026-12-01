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
end
