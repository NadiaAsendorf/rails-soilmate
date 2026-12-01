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

  def latest_proposal_message
    messages.where.not(proposal: nil).last
  end
end
