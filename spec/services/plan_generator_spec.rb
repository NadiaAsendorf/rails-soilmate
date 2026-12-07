require "rails_helper"

RSpec.describe PlanGenerator do
  include ActiveJob::TestHelper

  let(:april) { Date.new(2027, 4, 10) }
  let(:user) { create(:user, food_preferences: "") }
  let(:space) { create(:space, user: user, name: "Berlin Balcony", area_m2: 6, sun_hours_per_day: 6.5) }

  # Sowing window March–May, needs 6 h of sun: fits the balcony in April
  let!(:tomato) do
    create(:crop, name: "Tomato", sun_hours_min: 6, sow_from_month: 3, sow_to_month: 5, days_to_harvest: 80)
  end
  # Sowing window March–September, needs 4 h of sun: fits
  let!(:lettuce) do
    create(:crop, name: "Lettuce", sun_hours_min: 4, sow_from_month: 3, sow_to_month: 9, days_to_harvest: 45)
  end

  def generate(today: april)
    described_class.new(space, today: today).call
  end

  describe "a successful plan" do
    subject(:plan) { generate }

    it "saves a plan for the space" do
      expect(plan).to be_persisted
      expect(plan.space).to eq(space)
      expect(plan.starts_on).to eq(april)
    end

    it "names the plan after the space and month" do
      expect(plan.title).to eq("Berlin Balcony – April 2027")
    end

    it "plants the crops that fit the space and the season" do
      expect(plan.plantings.map(&:crop)).to contain_exactly(tomato, lettuce)
    end

    it "shares the space area evenly between the crops" do
      expect(plan.plantings.map(&:area_m2)).to all(eq(3))
    end

    it "sets the sowing date and expected harvest date" do
      tomato_planting = plan.plantings.find_by(crop: tomato)

      expect(tomato_planting.planted_on).to eq(april)
      expect(tomato_planting.expected_harvest_on).to eq(april + 80)
      expect(tomato_planting).to be_seedling
    end

    it "starts today with buying supplies and a sowing task for each crop" do
      sowing_tasks = plan.tasks.where(due_on: april)

      expect(sowing_tasks.pluck(:title)).to contain_exactly("Get your seeds and supplies", "Sow the tomato",
                                                            "Sow the lettuce")
    end

    # The care is planned by a background job (CareTaskPlanJob)
    it "schedules watering every two days for the first week" do
      perform_enqueued_jobs { plan }
      tomato_watering = plan.tasks.watering.where(planting: plan.plantings.find_by(crop: tomato))

      expect(tomato_watering.pluck(:due_on)).to include(april + 2, april + 4, april + 6)
    end

    it "fills in the impact estimates" do
      expected = PlanEstimates.new(plan).call

      expect(plan).to have_attributes(expected)
      expect(plan.estimated_harvest_g).to be > 0
    end
  end

  describe "choosing crops" do
    it "skips crops that need more sun than the space gets" do
      create(:crop, name: "Pepper", sun_hours_min: 8, sow_from_month: 3, sow_to_month: 5)

      expect(generate.plantings.map(&:crop)).to contain_exactly(tomato, lettuce)
    end

    it "skips crops that are out of their sowing season" do
      create(:crop, name: "Kale", sun_hours_min: 4, sow_from_month: 6, sow_to_month: 8)

      expect(generate.plantings.map(&:crop)).to contain_exactly(tomato, lettuce)
    end

    it "understands sowing seasons that run over New Year" do
      basil = create(:crop, name: "Basil", sun_hours_min: 5, sow_from_month: 9, sow_to_month: 2)

      january_plan = generate(today: Date.new(2027, 1, 15))

      expect(january_plan.plantings.map(&:crop)).to contain_exactly(basil)
    end

    it "picks at most #{PlanGenerator::MAX_CROPS} crops" do
      %w[Arugula Beans Chard].each do |name|
        create(:crop, name: name, sun_hours_min: 4, sow_from_month: 3, sow_to_month: 5)
      end

      expect(generate.plantings.count).to eq(PlanGenerator::MAX_CROPS)
    end

    it "puts the crops the user likes to eat first" do
      %w[Arugula Beans Chard].each do |name|
        create(:crop, name: name, sun_hours_min: 4, sow_from_month: 3, sow_to_month: 5)
      end
      user.update!(food_preferences: "tomatoes and salad")

      expect(generate.plantings.map(&:crop)).to include(tomato)
    end
  end

  describe "with the AI" do
    let(:ai_picker) { instance_double(AiCropPicker) }

    before { allow(AiCropPicker).to receive(:new).and_return(ai_picker) }

    it "plants the crops the AI chose and keeps its summary" do
      allow(ai_picker).to receive(:call).and_return(crops: [lettuce], summary: "Lettuce is quick and easy.")

      plan = generate

      expect(plan.plantings.map(&:crop)).to eq([lettuce])
      expect(plan.plantings.first.area_m2).to eq(6)
      expect(plan.summary).to eq("Lettuce is quick and easy.")
    end

    it "only lets the AI choose from crops that fit the space and the season" do
      create(:crop, name: "Pepper", sun_hours_min: 8, sow_from_month: 3, sow_to_month: 5)
      allow(ai_picker).to receive(:call).and_return(nil)

      generate

      expect(AiCropPicker).to have_received(:new).with(space, contain_exactly(tomato, lettuce), today: april)
    end

    it "falls back to the simple rules when the AI has no answer" do
      allow(ai_picker).to receive(:call).and_return(nil)

      plan = generate

      expect(plan.plantings.map(&:crop)).to contain_exactly(tomato, lettuce)
      expect(plan.summary).to eq("A starter plan with Lettuce and Tomato, picked for your sun and the season.")
    end
  end

  describe "when no crop fits" do
    let(:space) { create(:space, user: user, sun_hours_per_day: 1) }

    it "does not save a plan and explains why" do
      plan = nil

      expect { plan = generate }.not_to change(Plan, :count)
      expect(plan).not_to be_persisted
      expect(plan.errors.full_messages.first).to include("No crops fit this space")
    end
  end
end
