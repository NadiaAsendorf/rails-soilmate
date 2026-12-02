class Space < ApplicationRecord
  belongs_to :user
  has_many :plans, dependent: :destroy
  has_many :chats, dependent: :destroy # planning chats for this space

  enum :kind, { balcony: "balcony", terrace: "terrace", garden: "garden" }, validate: true
  enum :orientation, { north: "north", east: "east", south: "south", west: "west" },
       validate: { allow_nil: true }

  # Optional photo of the space (Active Storage). Later the AI can use it for more precise advice.
  has_one_attached :photo

  # Image types we accept for the photo (HEIC is the default format on iPhones)
  PHOTO_TYPES = %w[image/jpeg image/png image/webp image/heic].freeze
  PHOTO_MAX_SIZE = 10.megabytes

  validates :name, :city, presence: true
  validates :area_m2, numericality: { greater_than: 0 }, allow_nil: true
  validates :sun_hours_per_day, numericality: { in: 0..24 }, allow_nil: true
  validate :photo_is_an_image

  # The coordinates decide the season and the weather alerts, so look them up
  # from the city, unless they were given on purpose (e.g. by the seeds)
  before_save :locate_city, if: -> { will_save_change_to_city? && !will_save_change_to_latitude? }

  private

  # Rails has no built-in validation for uploads, so we check the type and size ourselves
  def photo_is_an_image
    return unless photo.attached?

    errors.add(:photo, "must be a JPG, PNG, WEBP or HEIC image") unless photo.content_type.in?(PHOTO_TYPES)
    errors.add(:photo, "must be smaller than 10 MB") if photo.byte_size > PHOTO_MAX_SIZE
  end

  def locate_city
    location = CityLocator.new(city).call
    assign_attributes(location) if location
  end
end
