# One message in a chat: from the gardener ("user") or from Soilmate ("assistant").
class Message < ApplicationRecord
  # touch: true updates the chat's updated_at, so recent chats come first
  belongs_to :chat, touch: true

  enum :role, { user: "user", assistant: "assistant" }, validate: true

  validates :content, presence: true
end
