require "rails_helper"

RSpec.describe Message, type: :model do
  it "has a valid factory" do
    expect(build(:message)).to be_valid
  end

  describe "associations" do
    it { should belong_to(:chat).touch(true) }
  end

  describe "enums" do
    it do
      should define_enum_for(:role)
        .with_values(user: "user", assistant: "assistant")
        .backed_by_column_of_type(:string)
        .validating
    end
  end

  describe "validations" do
    it { should validate_presence_of(:content) }
  end

  describe "#proposal?" do
    it "is true when Soilmate proposed a plan in this message" do
      expect(build(:message, proposal: { "crops" => [] })).to be_proposal
      expect(build(:message, proposal: nil)).not_to be_proposal
    end
  end

  describe "#approved?" do
    it "is true once the gardener approved this proposal" do
      expect(build(:message, approved_at: Time.current)).to be_approved
      expect(build(:message, approved_at: nil)).not_to be_approved
    end
  end
end
