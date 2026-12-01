class Planting < ApplicationRecord
  belongs_to :plan
  belongs_to :crop
  has_many :tasks, dependent: :destroy
  has_many :harvests, dependent: :destroy
  has_many :chats, dependent: :nullify # keep the conversation if the crop is removed

  enum :stage, { seedling: "seedling", growing: "growing", fruiting: "fruiting",
                 harvesting: "harvesting", done: "done" },
       default: "seedling", validate: true

  validates :area_m2, numericality: { greater_than: 0 }, allow_nil: true

  def display_name
    "#{crop.name} (#{plan.title})"
  end
end
