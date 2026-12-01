require "rails_helper"

RSpec.describe GuideStep, type: :model do
  it "has a valid factory" do
    expect(build(:guide_step)).to be_valid
  end

  describe "associations" do
    it { should belong_to(:task) }
  end

  describe "enums" do
    it do
      should define_enum_for(:callout_kind)
        .with_values(tip: "tip", warning: "warning", boost: "boost")
        .backed_by_column_of_type(:string)
        .validating(allowing_nil: true)
    end
  end

  describe "validations" do
    it { should validate_presence_of(:title) }
    it { should validate_presence_of(:body) }
    it { should validate_numericality_of(:position).only_integer.is_greater_than(0) }
  end
end
