require "rails_helper"

RSpec.describe Harvest, type: :model do
  it "has a valid factory" do
    expect(build(:harvest)).to be_valid
  end

  describe "associations" do
    it { should belong_to(:planting) }
  end

  describe "validations" do
    it { should validate_presence_of(:harvested_on) }
    it { should validate_presence_of(:weight_g) }
    it { should validate_numericality_of(:weight_g).only_integer.is_greater_than(0) }
    # A typo like 1000000000000000 g used to crash the save (too big for the column): now it's a form error
    it { should validate_numericality_of(:weight_g).is_less_than_or_equal_to(Harvest::MAX_WEIGHT_G) }
  end

  describe "what a harvest saved" do
    let(:crop) { create(:crop, price_cents_per_kg: 900, co2_g_per_kg: 1400, plastic_g_per_kg: 30) }
    let(:harvest) { build(:harvest, weight_g: 320, planting: build(:planting, crop: crop)) }

    it "is worth the crop's price per kg" do
      # 0.32 kg × 9.00 € = 2.88 €
      expect(harvest.money_saved_cents).to eq(288)
    end

    it "saved the crop's CO₂ per kg" do
      expect(harvest.co2_saved_g).to eq(448)
    end

    it "saved the crop's plastic packaging per kg" do
      expect(harvest.plastic_saved_g).to eq(10)
    end

    it "counts missing crop data as zero" do
      crop.plastic_g_per_kg = nil

      expect(harvest.plastic_saved_g).to eq(0)
    end
  end

  describe ".for_plans" do
    it "returns only the harvests from the given plans" do
      my_plan = create(:plan)
      mine = create(:harvest, planting: create(:planting, plan: my_plan))
      create(:harvest) # from another plan

      expect(Harvest.for_plans(Plan.where(id: my_plan.id))).to contain_exactly(mine)
    end
  end
end
