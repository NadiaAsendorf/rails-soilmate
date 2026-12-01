require "rails_helper"

RSpec.describe Planting, type: :model do
  it "has a valid factory" do
    expect(build(:planting)).to be_valid
  end

  describe "associations" do
    it { should belong_to(:plan) }
    it { should belong_to(:crop) }
    it { should have_many(:tasks).dependent(:destroy) }
    it { should have_many(:harvests).dependent(:destroy) }
    it { should have_many(:chats).dependent(:nullify) }
  end

  describe "enums" do
    it do
      should define_enum_for(:stage)
        .with_values(seedling: "seedling", growing: "growing", fruiting: "fruiting",
                     harvesting: "harvesting", done: "done")
        .backed_by_column_of_type(:string)
        .with_default("seedling")
        .validating
    end
  end

  describe "validations" do
    it { should validate_numericality_of(:area_m2).is_greater_than(0).allow_nil }
  end

  describe "#display_name" do
    it "shows the crop and the plan it belongs to, for dropdowns" do
      planting = build(:planting, crop: build(:crop, name: "Basil"), plan: build(:plan, title: "Balcony garden"))

      expect(planting.display_name).to eq("Basil (Balcony garden)")
    end
  end
end
