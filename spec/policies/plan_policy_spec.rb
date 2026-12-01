require "rails_helper"

RSpec.describe PlanPolicy, type: :policy do
  subject { described_class }

  let(:owner) { create(:user) }
  let(:stranger) { create(:user) }
  let(:plan) { create(:plan, space: create(:space, user: owner)) }

  permissions :show?, :create?, :new?, :update?, :edit?, :destroy? do
    it "allows the owner of the space" do
      expect(subject).to permit(owner, plan)
    end

    it "denies other users" do
      expect(subject).not_to permit(stranger, plan)
    end
  end

  permissions :pick_space? do
    it "lets any logged-in user choose which of their spaces to plan" do
      expect(subject).to permit(owner, Plan)
    end
  end

  describe "Scope" do
    it "only returns plans from the user's own spaces" do
      own_plan = plan
      create(:plan) # someone else's plan

      expect(PlanPolicy::Scope.new(owner, Plan).resolve).to contain_exactly(own_plan)
    end
  end
end
