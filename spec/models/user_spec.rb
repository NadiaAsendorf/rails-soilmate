require "rails_helper"

RSpec.describe User, type: :model do
  it "has a valid factory" do
    expect(build(:user)).to be_valid
  end

  describe "associations" do
    it { should have_many(:spaces).dependent(:destroy) }
    it { should have_many(:plans).through(:spaces) }
    it { should have_many(:chats).dependent(:destroy) }
  end

  describe "enums" do
    it do
      should define_enum_for(:care_style)
        .with_values(daily_ritual: "daily_ritual", weekend_batch: "weekend_batch")
        .backed_by_column_of_type(:string)
        .validating(allowing_nil: true)
    end
  end

  describe "validations" do
    it { should validate_numericality_of(:weekly_minutes).only_integer.is_greater_than(0).allow_nil }
    it { should validate_numericality_of(:household_adults).only_integer.is_greater_than_or_equal_to(0).allow_nil }
    it { should validate_numericality_of(:household_kids).only_integer.is_greater_than_or_equal_to(0).allow_nil }
  end

  describe "#plans" do
    it "returns the plans of all the user's spaces" do
      user = create(:user)
      balcony_plan = create(:plan, space: create(:space, user: user))
      garden_plan = create(:plan, space: create(:space, user: user, kind: "garden"))
      create(:plan) # belongs to someone else

      expect(user.plans).to contain_exactly(balcony_plan, garden_plan)
    end
  end
end
