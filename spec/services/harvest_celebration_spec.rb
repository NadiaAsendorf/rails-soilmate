require "rails_helper"

RSpec.describe HarvestCelebration do
  let(:user) { create(:user) }
  let(:plan) { create(:plan, space: create(:space, user: user)) }
  let(:crop) do
    create(:crop, name: "Pea Shoots", price_cents_per_kg: 4000, co2_g_per_kg: 1000, plastic_g_per_kg: 150)
  end
  let(:planting) { create(:planting, plan: plan, crop: crop, variety: nil) }

  def celebrate(weight_g)
    described_class.new(create(:harvest, planting: planting, weight_g: weight_g)).call
  end

  it "says what this harvest saved" do
    result = celebrate(80)

    expect(result).to include(crop_name: "Pea Shoots", weight_g: 80, money_saved_cents: 320, co2_saved_g: 80,
                              plastic_saved_g: 12)
  end

  # Fun comparisons so the small numbers mean something
  it "compares the CO₂ with driving and the plastic with punnets" do
    result = celebrate(1500) # 1.5 kg CO₂, 225 g plastic

    expect(result).to include(car_km: 10.0, punnets: 15)
  end

  it "celebrates the very first harvest" do
    expect(celebrate(50)[:first]).to be(true)
    expect(celebrate(50)[:first]).to be(false)
  end

  # Levels by everything picked so far (all plans and spaces)
  it "gives a level with the progress to the next one" do
    result = celebrate(1_250)

    expect(result[:total_g]).to eq(1_250)
    expect(result[:level]).to include(name: "Sprout", next_name: "Gardener", next_at_g: 2_000, percent: 50)
  end

  it "notices when this harvest reaches a new level" do
    celebrate(400)

    expect(celebrate(200)).to include(level_up: true)
    expect(celebrate(100)).to include(level_up: false)
  end

  it "has no next level at the top" do
    expect(celebrate(30_000)[:level]).to include(name: "Master Grower", next_name: nil, percent: 100)
  end
end
