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

  # "This season so far": the running totals of the active plans' harvests (ImpactCalculator's actual)
  it "adds this season's running totals" do
    celebrate(80)
    result = celebrate(120) # 200 g in all: €8, 200 g CO₂, 30 g plastic

    expect(result[:season]).to include(harvest_g: 200, money_saved_cents: 800, co2_saved_g: 200)
  end

  it "leaves archived plans out of this season" do
    old_plan = create(:plan, space: plan.space, status: "archived")
    create(:harvest, planting: create(:planting, plan: old_plan, crop: crop), weight_g: 500)

    expect(celebrate(80)[:season][:harvest_g]).to eq(80)
  end

  # Levels confused gardeners in the thank-you, so there are none
  it "has no gardener levels" do
    expect(celebrate(1_250).keys).not_to include(:level, :level_up)
  end
end
