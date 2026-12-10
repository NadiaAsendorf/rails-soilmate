require "rails_helper"

RSpec.describe Plan, type: :model do
  it "has a valid factory" do
    expect(build(:plan)).to be_valid
  end

  # The weeks of care come from a background job (CareTaskPlanJob) about 20 seconds after a plan is made:
  # until then Today says so and reloads itself
  describe "#care_pending?" do
    let(:plan) { create(:plan, created_at: 30.seconds.ago) }

    it "is true for a brand-new plan with only today's tasks" do
      create(:task, plan: plan, due_on: Date.today)

      expect(plan.care_pending?).to be(true)
    end

    it "is false once tasks after today are planned" do
      create(:task, plan: plan, due_on: Date.tomorrow)

      expect(plan.care_pending?).to be(false)
    end

    it "doesn't count a weather alert for tomorrow as planned care" do
      create(:task, plan: plan, due_on: Date.tomorrow, kind: "weather_alert")

      expect(plan.care_pending?).to be(true)
    end

    it "stops waiting after a few minutes (the job gave up or had nothing to plan)" do
      plan.update!(created_at: (Plan::CARE_PLANNING_TIME + 1.minute).ago)

      expect(plan.care_pending?).to be(false)
    end

    it "is false for an archived plan" do
      plan.update!(status: "archived")

      expect(plan.care_pending?).to be(false)
    end
  end

  describe "associations" do
    it { should belong_to(:space) }
    it { should have_one(:user).through(:space) }
    it { should have_many(:plantings).dependent(:destroy) }
    it { should have_many(:tasks).dependent(:destroy) }
    it { should have_many(:chats).dependent(:nullify) }
    it { should have_many(:harvests).through(:plantings) }
  end

  describe "enums" do
    it do
      should define_enum_for(:status)
        .with_values(active: "active", archived: "archived")
        .backed_by_column_of_type(:string)
        .with_default("active")
        .validating
    end
  end

  describe "validations" do
    it { should validate_presence_of(:title) }
  end

  it "belongs to the user who owns its space" do
    user = create(:user)
    plan = create(:plan, space: create(:space, user: user))

    expect(plan.user).to eq(user)
  end

  it "is active when created" do
    expect(create(:plan)).to be_active
  end

  describe "one active plan per space" do
    let(:space) { create(:space) }

    before { create(:plan, space: space, title: "Spring") }

    it "does not allow a second active plan in the same space" do
      second = build(:plan, space: space, status: "active")

      expect(second).not_to be_valid
      expect(second.errors[:status]).to include("can't be active: this space already has an active plan (Spring)")
    end

    it "allows archived plans next to the active one" do
      expect(build(:plan, space: space, status: "archived")).to be_valid
    end

    it "allows an active plan in each space" do
      expect(build(:plan, space: create(:space, user: space.user))).to be_valid
    end

    it "is also enforced by the database, even if validations are skipped" do
      second = build(:plan, space: space)

      expect { second.save!(validate: false) }.to raise_error(ActiveRecord::RecordNotUnique)
    end
  end

  describe "#growing_plantings" do
    it "leaves out crops that are done or died" do
      plan = create(:plan)
      growing = create(:planting, plan: plan, stage: "growing")
      create(:planting, plan: plan, stage: "done")
      create(:planting, plan: plan, health: "died")

      expect(plan.growing_plantings).to eq([growing])
    end
  end
end
