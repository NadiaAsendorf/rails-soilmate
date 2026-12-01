require "rails_helper"

RSpec.describe Chat, type: :model do
  it "has a valid factory" do
    expect(build(:chat)).to be_valid
  end

  describe "associations" do
    it { should belong_to(:user) }
    it { should belong_to(:planting).optional }
    it { should have_many(:messages).dependent(:destroy) }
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
