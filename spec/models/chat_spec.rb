require "rails_helper"

RSpec.describe Chat, type: :model do
  it "has a valid factory" do
    expect(build(:chat)).to be_valid
  end

  describe "associations" do
    it { should belong_to(:user) }
    it { should belong_to(:planting).optional }
    it { should have_many(:messages).dependent(:destroy) }
    it { should belong_to(:space).optional }
    it { should belong_to(:plan).optional }
  end

  describe "enums" do
    it do
      should define_enum_for(:kind)
        .with_values(question: "question", planning: "planning")
        .backed_by_column_of_type(:string)
        .with_default("question")
        .validating
    end
  end

  it "needs a space when it is a planning chat" do
    chat = build(:chat, kind: "planning", space: nil)

    expect(chat).not_to be_valid
    expect(chat.errors[:space]).to include("can't be blank")
  end

  describe ".find_or_start" do
    let(:user) { create(:user) }
    let(:planting) { create(:planting, crop: create(:crop, name: "Basil")) }

    it "starts a general chat" do
      chat = Chat.find_or_start(user: user, planting: nil)

      expect(chat).to have_attributes(user: user, title: "Ask Soilmate", planting: nil, kind: "question")
      expect(chat).to be_new_record
    end

    it "reopens a general chat that has no messages yet, instead of piling up empty ones" do
      empty = create(:chat, user: user, title: "Ask Soilmate")

      expect(Chat.find_or_start(user: user, planting: nil)).to eq(empty)
    end

    it "does not reopen a general chat that already has messages" do
      used = create(:chat, user: user, title: "Ask Soilmate")
      create(:message, chat: used)

      expect(Chat.find_or_start(user: user, planting: nil)).to be_new_record
    end

    it "reopens the chat about the same planting" do
      existing = create(:chat, user: user, planting: planting, title: "About your basil")
      create(:message, chat: existing)

      expect(Chat.find_or_start(user: user, planting: planting)).to eq(existing)
    end
  end

  describe "#latest_proposal_message" do
    it "returns the most recent message with a plan proposal" do
      chat = create(:chat)
      create(:message, chat: chat, role: "assistant", proposal: { "crops" => [] }, created_at: 5.minutes.ago)
      latest = create(:message, chat: chat, role: "assistant", proposal: { "crops" => [] }, created_at: 1.minute.ago)
      create(:message, chat: chat, role: "user", content: "Thanks!")

      expect(chat.latest_proposal_message).to eq(latest)
    end
  end

  describe "validations" do
    it { should validate_presence_of(:title) }
  end

  it "returns its messages oldest first, like a conversation" do
    chat = create(:chat)
    second = create(:message, chat: chat, created_at: 1.minute.ago)
    first = create(:message, chat: chat, created_at: 5.minutes.ago)

    expect(chat.messages).to eq([first, second])
  end

  describe ".title_for" do
    it "names a chat about a planting after its crop" do
      planting = build(:planting, crop: build(:crop, name: "Basil"))

      expect(Chat.title_for(planting)).to eq("About your basil")
    end

    it "uses a general title otherwise" do
      expect(Chat.title_for(nil)).to eq("Ask Soilmate")
    end
  end
end
