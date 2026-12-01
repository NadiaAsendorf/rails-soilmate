require "rails_helper"

RSpec.describe MessagePolicy, type: :policy do
  subject { described_class }

  let(:owner) { create(:user) }
  let(:chat) { create(:chat, user: owner) }

  permissions :create? do
    it "lets me write in my own chat" do
      expect(subject).to permit(owner, Message.new(chat: chat))
    end

    it "does not let me write in someone else's chat" do
      expect(subject).not_to permit(create(:user), Message.new(chat: chat))
    end
  end

  permissions :approve? do
    let(:proposal) { build(:message, chat: chat, role: "assistant", proposal: { "crops" => [] }) }

    it "lets me approve a plan proposed in my chat" do
      expect(subject).to permit(owner, proposal)
    end

    it "does not let others approve it" do
      expect(subject).not_to permit(create(:user), proposal)
    end

    it "does not approve a message without a proposal" do
      expect(subject).not_to permit(owner, build(:message, chat: chat, proposal: nil))
    end
  end
end
