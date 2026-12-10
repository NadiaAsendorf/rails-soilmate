require "rails_helper"

RSpec.describe CareTaskPlanner do
  let(:today) { Date.new(2027, 4, 10) }
  let(:user) { create(:user, weekly_minutes: 30, care_style: "daily_ritual") }
  let(:plan) { create(:plan, space: create(:space, user: user)) }
  let(:basil) do
    create(:crop, name: "Basil", days_to_harvest: 50,
                  watch_out: "Aphids hide under young leaves.",
                  ready_sign: "Pick once it has 3–4 pairs of leaves.",
                  care_tip: "Pinch off the top pair of leaves every week.")
  end
  let!(:planting) do
    create(:planting, plan: plan, crop: basil, planted_on: today, expected_harvest_on: today + 50)
  end

  def plan_tasks(use_ai: false)
    described_class.new(plan, today: today, use_ai: use_ai).call
    plan.tasks.reload
  end

  # PlanBuilder saves day 1 at once and leaves the care to a background job (CareTaskPlanJob)
  describe "in two parts" do
    it "#start saves only the first day: supplies and sowing" do
      described_class.new(plan, today: today, use_ai: false).start

      expect(plan.tasks.pluck(:title)).to contain_exactly("Get your seeds and supplies", "Sow the basil")
    end

    # Changing a plan twice (or a crop added later) must not stack up "Get your seeds and supplies" cards:
    # one stays, moved to the new day; its shopping list is read live, so it lists the new crops too
    it "#start keeps one supplies task while it's still to do, moved to today" do
      described_class.new(plan, today: today - 2, use_ai: false).start
      mint = create(:planting, plan: plan, crop: create(:crop, name: "Mint"), planted_on: today)

      described_class.new(plan, today: today, use_ai: false, plantings: [mint]).start

      supplies = plan.tasks.where(title: Task::SUPPLIES_TITLE)
      expect(supplies.count).to eq(1)
      expect(supplies.first.due_on).to eq(today)
      expect(plan.tasks.pluck(:title)).to include("Sow the mint")
    end

    it "#start adds a new supplies task once the last one is done (new seeds to buy)" do
      described_class.new(plan, today: today - 2, use_ai: false).start
      plan.tasks.where(title: Task::SUPPLIES_TITLE).update_all(status: "done")
      mint = create(:planting, plan: plan, crop: create(:crop, name: "Mint"), planted_on: today)

      described_class.new(plan, today: today, use_ai: false, plantings: [mint]).start

      expect(plan.tasks.where(title: Task::SUPPLIES_TITLE).pending.count).to eq(1)
    end

    it "#care saves the weeks of care without sowing again" do
      described_class.new(plan, today: today, use_ai: false).care

      expect(plan.tasks.watering).not_to be_empty
      expect(plan.tasks.pluck(:title)).not_to include("Sow the basil")
    end
  end

  # A crop added to a running plan (PlanUpdater) gets its own first tasks, the others nothing new
  it "plans only for the plantings it is given" do
    mint = create(:planting, plan: plan, crop: create(:crop, name: "Mint"), planted_on: today)

    described_class.new(plan, today: today, use_ai: false, plantings: [mint]).call

    expect(plan.tasks.where(planting: planting)).to be_empty
    expect(plan.tasks.where(planting: mint)).not_to be_empty
    expect(plan.tasks.pluck(:title)).to include("Sow the mint")
  end

  it "plans no care for a plant that died" do
    planting.update!(status: "died")

    expect(plan_tasks).to be_empty
  end

  describe "rule-based tasks (no AI)" do
    it "sows a new crop today, with step-by-step guidance" do
      sow = plan_tasks.find_by(title: "Sow the basil")

      expect(sow.due_on).to eq(today)
      expect(sow.guide_steps.map(&:title)).to eq(["Prepare the pot", "Sow", "Water gently"])
    end

    it "waters a crop that is already growing from today on" do
      planting.update!(planted_on: today - 20)

      expect(plan_tasks.watering.order(:due_on).pluck(:due_on).first).to eq(today)
    end

    it "doesn't ask to sow a crop that is already growing" do
      planting.update!(planted_on: today - 20)

      expect(plan_tasks.pluck(:title)).not_to include("Sow the basil")
    end

    it "plans watering over the next three weeks, each with a guide" do
      watering = plan_tasks.watering

      expect(watering.pluck(:due_on)).to eq([2, 4, 6, 10, 14, 18].map { |day| today + day })
      expect(watering.first.guide_steps.pluck(:title)).to eq(["Check the soil", "Water at the base"])
    end

    it "turns the crop's guidance into tasks: a tip and a check for problems" do
      tasks = plan_tasks

      tip = tasks.find_by(title: "This week's tip for your basil")
      check = tasks.find_by(title: "Check your basil for problems")
      expect(tip.guide_steps.first.body).to eq("Pinch off the top pair of leaves every week.")
      expect(check.guide_steps.map(&:body)).to include("Aphids hide under young leaves.")
    end

    it "adds an 'is it ready?' check when the first harvest is within three weeks" do
      planting.update!(planted_on: today - 40, expected_harvest_on: today + 10)

      ready = plan_tasks.find_by(title: "Is your basil ready to pick?")

      expect(ready.due_on).to eq(today + 10)
      expect(ready.guide_steps.map(&:body).join).to include("Pick once it has 3–4 pairs of leaves.", "Log harvest")
    end
  end

  it "never plans tasks for a finished crop" do
    planting.update!(stage: "done")

    expect(plan_tasks).to be_empty
  end
end
