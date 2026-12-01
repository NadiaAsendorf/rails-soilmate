require "rails_helper"

RSpec.describe Plan, type: :model do
  it "has a valid factory" do
    expect(build(:plan)).to be_valid
  end

  describe "associations" do
    it { should belong_to(:space) }
    it { should have_one(:user).through(:space) }
    it { should have_many(:plantings).dependent(:destroy) }
    it { should have_many(:tasks).dependent(:destroy) }
    it { should have_many(:chats).dependent(:nullify) }
    it { should have_many(:harvests).through(:plantings) }
  end

  describe "enums" do
    it do
      should define_enum_for(:status)
        .with_values(active: "active", archived: "archived")
        .backed_by_column_of_type(:string)
        .with_default("active")
        .validating
    end
  end

  describe "validations" do
    it { should validate_presence_of(:title) }
  end

  it "belongs to the user who owns its space" do
    user = create(:user)
    plan = create(:plan, space: create(:space, user: user))

    expect(plan.user).to eq(user)
  end

  it "is active when created" do
    expect(create(:plan)).to be_active
  end
end
