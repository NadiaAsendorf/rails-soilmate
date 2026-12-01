require "rails_helper"

RSpec.describe TaskPolicy do
  let(:owner) { create(:user) }
  let(:task) { create(:task, plan: create(:plan, space: create(:space, user: owner))) }

  it "lets the owner see and tick a task" do
    policy = described_class.new(owner, task)

    expect(policy.show?).to be(true)
    expect(policy.update?).to be(true)
  end

  it "stops other users" do
    policy = described_class.new(create(:user), task)

    expect(policy.show?).to be(false)
    expect(policy.update?).to be(false)
  end
end
