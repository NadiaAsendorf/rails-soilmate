# A conversation with Soilmate, the AI assistant.
# It can be about one planting ("About your basil") or general.
class Chat < ApplicationRecord
  belongs_to :user
  belongs_to :planting, optional: true
  has_many :messages, -> { order(:created_at) }, dependent: :destroy

  validates :title, presence: true

  def self.title_for(planting)
    planting ? "About your #{planting.crop.name.downcase}" : "Ask Soilmate"
  end
end
