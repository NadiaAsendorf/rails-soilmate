require "rails_helper"

RSpec.describe PlanEstimates do
  let(:user) { create(:user, household_adults: 2, household_kids: 0) }
  let(:plan) { create(:plan, space: create(:space, user: user)) }
  let(:tomato) do
    create(:crop, yield_g_per_m2: 4000, price_cents_per_kg: 900, co2_g_per_kg: 1400, plastic_g_per_kg: 30)
  end
  let(:basil) do
    create(:crop, yield_g_per_m2: 1000, price_cents_per_kg: 4000, co2_g_per_kg: 600, plastic_g_per_kg: 60)
  end

  before do
    create(:planting, plan: plan, crop: tomato, area_m2: 1.5) # 6000 g a year
    create(:planting, plan: plan, crop: basil, area_m2: 1)    # 1000 g a year
  end

  subject(:estimates) { described_class.new(plan.reload).call }

  it "adds up the expected harvest: area × yield per m²" do
    expect(estimates[:estimated_harvest_g]).to eq(7000)
  end

  it "values the harvest at the crop's price per kg" do
    # 6 kg × 9.00 € + 1 kg × 40.00 € = 94.00 €
    expect(estimates[:estimated_money_saved_cents]).to eq(9400)
  end

  it "calculates CO₂ saved from the crop's CO₂ per kg" do
    # 6 kg × 1400 g + 1 kg × 600 g
    expect(estimates[:estimated_co2_saved_g]).to eq(9000)
  end

  it "calculates plastic packaging saved from the crop's plastic per kg" do
    # 6 kg × 30 g + 1 kg × 60 g
    expect(estimates[:estimated_plastic_saved_g]).to eq(240)
  end

  it "compares the harvest with what the household eats in a year" do
    # 7 kg out of 2 people × 80 kg = 4.375 %
    expect(estimates[:estimated_veg_share_percent]).to eq(4)
  end

  it "counts a household of at least one person" do
    user.update!(household_adults: nil, household_kids: nil)

    # 7 kg out of 80 kg = 8.75 %
    expect(estimates[:estimated_veg_share_percent]).to eq(9)
  end

  it "treats missing crop data as zero instead of crashing" do
    basil.update!(plastic_g_per_kg: nil)

    expect(estimates[:estimated_plastic_saved_g]).to eq(180)
  end
end
