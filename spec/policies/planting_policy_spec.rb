require "rails_helper"

RSpec.describe PlantingPolicy, type: :policy do
  subject { described_class }

  let(:owner) { create(:user) }
  let(:planting) { create(:planting, plan: create(:plan, space: create(:space, user: owner))) }

  permissions :show?, :update? do
    it "allows the owner of the space" do
      expect(subject).to permit(owner, planting)
    end

    it "denies other users" do
      expect(subject).not_to permit(create(:user), planting)
    end
  end
end
