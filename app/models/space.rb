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

  # The coordinates decide the season and the weather alerts, so look them up
  # from the city, unless they were given on purpose (e.g. by the seeds)
  before_save :locate_city, if: -> { will_save_change_to_city? && !will_save_change_to_latitude? }

  private

  def locate_city
    location = CityLocator.new(city).call
    assign_attributes(location) if location
  end
end
