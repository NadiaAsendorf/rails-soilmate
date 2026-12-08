require "rails_helper"

RSpec.describe Crop, type: :model do
  it "has a valid factory" do
    expect(build(:crop)).to be_valid
  end

  describe "associations" do
    it { should have_many(:plantings).dependent(:restrict_with_error) }
    it { should have_many(:crop_regions).dependent(:destroy) }
    it { should have_many(:regions).through(:crop_regions) }
    it { should belong_to(:suggested_by).class_name("User").optional }
    it { should have_one_attached(:photo) }
  end

  # Crops suggested by the AI wait for an admin's review
  describe "review" do
    it do
      should define_enum_for(:status).with_values(pending: "pending", approved: "approved", rejected: "rejected")
                                     .backed_by_column_of_type(:string).with_default("approved")
    end

    it do
      should define_enum_for(:source).with_values(catalog: "catalog", ai: "ai")
                                     .backed_by_column_of_type(:string).with_prefix.with_default("catalog")
    end
  end

  # Which crops a space may be offered: the catalog everywhere, AI crops only in their regions
  describe ".offered_for" do
    let(:brazil) { create(:region, code: "BR") }
    let(:germany) { create(:region, code: "DE") }
    let(:gardener) { create(:user) }
    let(:space) { create(:space, user: gardener, region: brazil) }

    def ai_crop(status:, region:, suggested_by: create(:user))
      create(:crop, :from_ai, status: status, suggested_by: suggested_by).tap do |crop|
        create(:crop_region, crop: crop, region: region)
      end
    end

    it "offers every approved catalog crop, wherever the space is" do
      tomato = create(:crop)

      expect(described_class.offered_for(space)).to include(tomato)
    end

    it "offers approved AI crops only in their regions" do
      jambu = ai_crop(status: "approved", region: brazil)
      kohlrabi = ai_crop(status: "approved", region: germany)

      expect(described_class.offered_for(space)).to include(jambu)
      expect(described_class.offered_for(space)).not_to include(kohlrabi)
    end

    it "offers a pending AI crop only to the gardener who added it" do
      mine = ai_crop(status: "pending", region: brazil, suggested_by: gardener)
      someone_elses = ai_crop(status: "pending", region: brazil)

      expect(described_class.offered_for(space)).to include(mine)
      expect(described_class.offered_for(space)).not_to include(someone_elses)
    end

    it "never offers a rejected crop" do
      rejected = ai_crop(status: "rejected", region: brazil, suggested_by: gardener)

      expect(described_class.offered_for(space)).not_to include(rejected)
    end
  end

  describe "#growing_in" do
    it "gives how the crop grows in a region, or nil without local data" do
      region = create(:region)
      crop = create(:crop)
      local = create(:crop_region, crop: crop, region: region)

      expect(crop.growing_in(region)).to eq(local)
      expect(crop.growing_in(create(:region))).to be_nil
      expect(crop.growing_in(nil)).to be_nil
    end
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
