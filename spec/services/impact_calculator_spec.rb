require "rails_helper"

RSpec.describe ImpactCalculator do
  let(:basil) { create(:crop, price_cents_per_kg: 4000, co2_g_per_kg: 600, plastic_g_per_kg: 60) }
  let(:plan) do
    create(:plan, estimated_harvest_g: 40_000, estimated_money_saved_cents: 20_000,
                  estimated_co2_saved_g: 30_000, estimated_plastic_saved_g: 1500)
  end
  let(:other_plan) do
    create(:plan, estimated_harvest_g: 10_000, estimated_money_saved_cents: 5_000,
                  estimated_co2_saved_g: 8_000, estimated_plastic_saved_g: 500)
  end

  before do
    planting = create(:planting, plan: plan, crop: basil)
    create(:harvest, planting: planting, weight_g: 80)
    create(:harvest, planting: planting, weight_g: 120)
  end

  subject(:impact) { described_class.new(Plan.where(id: [plan.id, other_plan.id])).call }

  describe "actual impact (from logged harvests)" do
    it "adds up the harvested weight" do
      expect(impact[:actual][:harvest_g]).to eq(200)
    end

    it "adds up money, CO₂ and plastic saved" do
      # 0.2 kg of basil × 40.00 €/kg = 8.00 €
      expect(impact[:actual][:money_saved_cents]).to eq(800)
      expect(impact[:actual][:co2_saved_g]).to eq(120)
      expect(impact[:actual][:plastic_saved_g]).to eq(12)
    end

    it "ignores harvests from other people's plans" do
      create(:harvest, weight_g: 5000)

      expect(impact[:actual][:harvest_g]).to eq(200)
    end
  end

  describe "expected impact (from the plans' estimates)" do
    it "adds up the estimates of all the plans" do
      expect(impact[:expected]).to eq(
        harvest_g: 50_000, money_saved_cents: 25_000, co2_saved_g: 38_000, plastic_saved_g: 2000
      )
    end
  end

  describe "with an archived plan from last season" do
    let(:old_plan) do
      create(:plan, status: "archived", estimated_harvest_g: 99_000,
                    space: create(:space, user: plan.space.user))
    end

    before { create(:harvest, planting: create(:planting, plan: old_plan, crop: basil), weight_g: 1000) }

    subject(:impact) { described_class.new(Plan.where(id: [plan.id, other_plan.id, old_plan.id])).call }

    it "compares only the active plans with what they expect" do
      expect(impact[:actual][:harvest_g]).to eq(200)
      expect(impact[:expected][:harvest_g]).to eq(50_000)
    end

    it "still counts its harvests in the all-time totals" do
      # 200 g this season + 1000 g last season; 1.2 kg of basil × 40.00 €/kg = 48.00 €
      expect(impact[:all_time]).to eq(harvest_g: 1200, money_saved_cents: 4800, co2_saved_g: 720, plastic_saved_g: 72)
    end
  end

  it "returns zeros when there is nothing yet" do
    empty = described_class.new(Plan.none).call

    expect(empty[:actual][:harvest_g]).to eq(0)
    expect(empty[:expected][:harvest_g]).to eq(0)
    expect(empty[:all_time][:harvest_g]).to eq(0)
  end

  # So the Impact page can show each space on its own, under the totals
  describe "per space" do
    it "gives each active plan's space its own actual and expected numbers" do
      plan.space.update!(name: "Balcony")
      other_plan.space.update!(name: "Rooftop")

      by_space = impact[:by_space]

      expect(by_space.map { |row| row[:space_name] }).to contain_exactly("Balcony", "Rooftop")
      balcony = by_space.find { |row| row[:space_name] == "Balcony" }
      expect(balcony[:actual][:harvest_g]).to eq(200)
      expect(balcony[:expected][:harvest_g]).to eq(40_000)
      expect(by_space.find { |row| row[:space_name] == "Rooftop" }[:actual][:harvest_g]).to eq(0)
    end
  end
end
