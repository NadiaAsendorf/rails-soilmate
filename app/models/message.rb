# One message in a chat: from the gardener ("user") or from Soilmate ("assistant").
class Message < ApplicationRecord
  # touch: true updates the chat's updated_at, so recent chats come first
  belongs_to :chat, touch: true

  enum :role, { user: "user", assistant: "assistant" }, validate: true

  validates :content, presence: true

  # In planning chats, Soilmate's messages carry a plan proposal (JSON), e.g.
  # { "title" => "...", "summary" => "...", "crops" => [{ "crop_id" => 1, "name" => "Basil", "area_m2" => 1.5 }] }
  def proposal?
    proposal.present?
  end

  # Set by ProposalApproval. An approved chat can get newer proposals ("Change my plan"), approved later.
  def approved?
    approved_at.present?
  end
end
