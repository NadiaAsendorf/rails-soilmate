require "rails_helper"

RSpec.describe CropRegion, type: :model do
  it "has a valid factory" do
    expect(build(:crop_region)).to be_valid
  end

  describe "associations" do
    it { should belong_to(:crop) }
    it { should belong_to(:region) }
  end

  describe "validations" do
    subject { create(:crop_region) }

    it { should validate_uniqueness_of(:crop_id).scoped_to(:region_id) }
    it { should validate_numericality_of(:sow_from_month).is_in(1..12).allow_nil }
    it { should validate_numericality_of(:sow_to_month).is_in(1..12).allow_nil }
    it { should validate_numericality_of(:days_to_harvest).only_integer.is_greater_than(0).allow_nil }
  end
end
