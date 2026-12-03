require "rails_helper"

RSpec.describe Crop, type: :model do
  it "has a valid factory" do
    expect(build(:crop)).to be_valid
  end

  describe "associations" do
    it { should have_many(:plantings).dependent(:restrict_with_error) }
  end

  describe "validations" do
    subject { build(:crop) } # uniqueness check needs an existing valid record

    it { should validate_presence_of(:name) }
    it { should validate_uniqueness_of(:name) }
    it { should validate_inclusion_of(:category).in_array(Crop::CATEGORIES).allow_nil }
    it { should validate_numericality_of(:sow_from_month).is_in(1..12).allow_nil }
    it { should validate_numericality_of(:sow_to_month).is_in(1..12).allow_nil }
    it { should validate_numericality_of(:spacing_cm).only_integer.is_greater_than(0).allow_nil }
    it { should validate_numericality_of(:seeds_per_packet).only_integer.is_greater_than(0).allow_nil }
  end

  describe "enums" do
    it do
      should define_enum_for(:start_with)
        .with_values(seeds: "seeds", young_plants: "young_plants", cloves: "cloves", seed_potatoes: "seed_potatoes",
                     grow_kit: "grow_kit")
        .backed_by_column_of_type(:string)
        .with_prefix
        .validating(allowing_nil: true)
    end
  end

  it "cannot be deleted while someone is growing it" do
    crop = create(:crop)
    create(:planting, crop: crop)

    expect(crop.destroy).to be(false)
    expect(crop.errors.full_messages).to include("Cannot delete record because dependent plantings exist")
  end

  describe "#fit_area" do
    it "caps the area at the crop's largest sensible area" do
      expect(build(:crop, max_area_m2: 0.25).fit_area(2)).to eq(0.25)
      expect(build(:crop, max_area_m2: 0.25).fit_area(0.1)).to eq(0.1)
    end

    it "keeps any area when the crop has no limit" do
      expect(build(:crop, max_area_m2: nil).fit_area(3)).to eq(3)
    end
  end

  describe "#photo_filenames" do
    it "lists the photo names to look for in app/assets/images/crops/, .jpg first" do
      expect(build(:crop, name: "Cherry Tomato").photo_filenames)
        .to eq(%w[crops/cherry-tomato.jpg crops/cherry-tomato.jpeg crops/cherry-tomato.png crops/cherry-tomato.webp])
      expect(build(:crop, name: "Potato (grow bag)").photo_filenames.first).to eq("crops/potato-grow-bag.jpg")
    end
  end

  # The crop picker groups the catalog by type, like a seed shop
  describe "#group" do
    it "puts each crop in a group a beginner recognises" do
      expect(build(:crop, name: "Cherry Tomato").group).to eq("Tomatoes, peppers & co")
      expect(build(:crop, name: "Blueberries").group).to eq("Berries & fruit")
      expect(build(:crop, name: "Carrot").group).to eq("Roots & onions")
      expect(build(:crop, name: "Pea Shoots").group).to eq("Quick trays & kits")
    end

    it "falls back to Other for a crop that isn't listed" do
      expect(build(:crop, name: "Mystery Melon").group).to eq("Other")
    end
  end
end
