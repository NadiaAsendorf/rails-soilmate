class Space < ApplicationRecord
  belongs_to :user
  has_many :plans, dependent: :destroy
  has_many :chats, dependent: :destroy # planning chats for this space

  enum :kind, { balcony: "balcony", terrace: "terrace", garden: "garden" }, validate: true
  enum :orientation, { north: "north", east: "east", south: "south", west: "west" },
       validate: { allow_nil: true }

  validates :name, :city, presence: true
  validates :area_m2, numericality: { greater_than: 0 }, allow_nil: true
  validates :sun_hours_per_day, numericality: { in: 0..24 }, allow_nil: true
end
