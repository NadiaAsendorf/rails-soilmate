require "rails_helper"

RSpec.describe ImpactPolicy, type: :policy do
  subject { described_class }

  permissions :show? do
    it "lets any logged-in user see their own impact page" do
      expect(subject).to permit(build(:user), :impact)
    end
  end
end
