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
  end

  it "cannot be deleted while someone is growing it" do
    crop = create(:crop)
    create(:planting, crop: crop)

    expect(crop.destroy).to be(false)
    expect(crop.errors.full_messages).to include("Cannot delete record because dependent plantings exist")
  end

  describe "#photo_filename" do
    it "names the photo after the crop, for app/assets/images/crops/" do
      expect(build(:crop, name: "Cherry Tomato").photo_filename).to eq("crops/cherry-tomato.jpg")
      expect(build(:crop, name: "Potato (grow bag)").photo_filename).to eq("crops/potato-grow-bag.jpg")
    end
  end
end
