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
  end
end
