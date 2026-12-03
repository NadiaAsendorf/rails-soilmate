require "rails_helper"

RSpec.describe HarvestPolicy, type: :policy do
  subject { described_class }

  let(:owner) { create(:user) }
  let(:stranger) { create(:user) }
  let(:planting) { create(:planting, plan: create(:plan, space: create(:space, user: owner))) }

  permissions :new?, :create? do
    it "allows logging a harvest for my own planting" do
      expect(subject).to permit(owner, Harvest.new(planting: planting))
    end

    it "denies logging a harvest for someone else's planting" do
      expect(subject).not_to permit(stranger, Harvest.new(planting: planting))
    end

    it "allows the form before a planting is chosen (validation explains what is missing)" do
      expect(subject).to permit(owner, Harvest.new)
    end
  end

  permissions :edit?, :update?, :destroy? do
    it "allows changing my own harvest" do
      expect(subject).to permit(owner, create(:harvest, planting: planting))
    end

    it "denies changing someone else's harvest" do
      expect(subject).not_to permit(stranger, create(:harvest, planting: planting))
    end
  end
end
