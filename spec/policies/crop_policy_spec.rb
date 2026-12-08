require "rails_helper"

# Only admins review the crops the AI added (approve or reject them)
RSpec.describe CropPolicy do
  let(:crop) { create(:crop, :from_ai) }

  it "lets only admins review a crop" do
    expect(described_class.new(create(:user, admin: true), crop).review?).to be(true)
    expect(described_class.new(create(:user), crop).review?).to be(false)
  end
end
