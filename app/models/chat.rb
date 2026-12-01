# A conversation with Soilmate, the AI assistant. Two kinds:
# - question: ask anything, in general or about one planting ("About your basil")
# - planning: Soilmate proposes a plan for a space; the gardener refines it
#   by chatting, then approves one proposal, which becomes a real Plan
class Chat < ApplicationRecord
  belongs_to :user
  belongs_to :planting, optional: true
  belongs_to :space, optional: true # the space being planned (planning chats)
  belongs_to :plan, optional: true  # the plan created from the approved proposal
  has_many :messages, -> { order(:created_at) }, dependent: :destroy

  enum :kind, { question: "question", planning: "planning" }, default: "question", validate: true

  validates :title, presence: true
  validates :space, presence: true, if: :planning?

  def self.title_for(planting)
    planting ? "About your #{planting.crop.name.downcase}" : "Ask Soilmate"
  end

  # The chat to open when the gardener asks a question (not saved yet if new):
  # - about a planting: its existing chat, so there is one chat per planting
  # - general: an unused general chat if there is one, so empty chats don't pile up
  def self.find_or_start(user:, planting:)
    chats = user.chats.question.where(planting: planting)
    chats = chats.where.missing(:messages) if planting.nil?

    chats.first || chats.build(title: title_for(planting))
  end

  def latest_proposal_message
    messages.where.not(proposal: nil).last
  end
end
