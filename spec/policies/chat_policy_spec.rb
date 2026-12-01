require "rails_helper"

RSpec.describe ChatPolicy, type: :policy do
  subject { described_class }

  let(:owner) { create(:user) }
  let(:stranger) { create(:user) }
  let(:chat) { create(:chat, user: owner) }

  permissions :show?, :create? do
    it "allows the owner of the chat" do
      expect(subject).to permit(owner, chat)
    end

    it "denies other users" do
      expect(subject).not_to permit(stranger, chat)
    end
  end

  permissions :create? do
    it "denies a chat about someone else's planting" do
      someone_elses_planting = create(:planting)

      expect(subject).not_to permit(owner, build(:chat, user: owner, planting: someone_elses_planting))
    end

    it "allows planning my own space" do
      expect(subject).to permit(owner, build(:chat, user: owner, kind: "planning", space: create(:space, user: owner)))
    end

    it "denies planning someone else's space" do
      expect(subject).not_to permit(owner, build(:chat, user: owner, kind: "planning", space: create(:space)))
    end
  end

  describe "Scope" do
    it "only returns the user's own chats" do
      create(:chat) # someone else's

      expect(ChatPolicy::Scope.new(owner, Chat).resolve).to contain_exactly(chat)
    end
  end
end
