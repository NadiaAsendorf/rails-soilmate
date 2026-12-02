require "rails_helper"

RSpec.describe UserPolicy, type: :policy do
  subject { described_class }

  let(:user) { create(:user) }

  permissions :edit?, :update? do
    it "lets me change my own profile" do
      expect(subject).to permit(user, user)
    end

    it "does not let me change someone else's" do
      expect(subject).not_to permit(user, create(:user))
    end
  end
end
