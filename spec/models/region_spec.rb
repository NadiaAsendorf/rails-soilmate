require "rails_helper"

RSpec.describe Region, type: :model do
  it "has a valid factory" do
    expect(build(:region)).to be_valid
  end

  describe "associations" do
    it { should have_many(:spaces).dependent(:nullify) }
    it { should have_many(:crop_regions).dependent(:destroy) }
  end

  describe "validations" do
    subject { build(:region) }

    it { should validate_presence_of(:name) }
    it { should validate_uniqueness_of(:code) }
    it { should allow_value("BR").for(:code) }
    it { should_not allow_value("Brazil").for(:code) }
  end

  describe ".for_code" do
    it "creates the region the first time a country appears, then reuses it" do
      region = described_class.for_code("jp", name: "Japan")

      expect(region).to have_attributes(code: "JP", name: "Japan")
      expect(described_class.for_code("JP", name: "Japan")).to eq(region)
    end

    it "returns nil without a code" do
      expect(described_class.for_code(nil, name: "Nowhere")).to be_nil
    end
  end
end
