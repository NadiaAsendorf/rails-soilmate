require "rails_helper"

RSpec.describe SpacePolicy do
  let(:owner) { create(:user) }
  let(:space) { create(:space, user: owner) }

  it "lets only the owner see a space" do
    expect(described_class.new(owner, space).show?).to be(true)
    expect(described_class.new(create(:user), space).show?).to be(false)
  end

  it "lets only the owner edit a space" do
    expect(described_class.new(owner, space).edit?).to be(true)
    expect(described_class.new(owner, space).update?).to be(true)
    expect(described_class.new(create(:user), space).update?).to be(false)
  end

  it "lets only the owner delete a space" do
    expect(described_class.new(owner, space).destroy?).to be(true)
    expect(described_class.new(create(:user), space).destroy?).to be(false)
  end

  it "scopes spaces to the user" do
    space
    create(:space)

    expect(described_class::Scope.new(owner, Space).resolve).to eq([space])
  end
end
