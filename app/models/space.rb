class Space < ApplicationRecord
  belongs_to :user
  has_many :plans, dependent: :destroy
  has_many :chats, dependent: :destroy # planning chats for this space

  # A windowsill is the only indoor kind: no frost or wind there (see #indoors?)
  enum :kind, { windowsill: "windowsill", balcony: "balcony", terrace: "terrace",
                garden: "garden", allotment: "allotment" }, validate: true
  enum :orientation, { north: "north", east: "east", south: "south", west: "west" },
       validate: { allow_nil: true }

  # The set-up: how the user grows. All optional (nil = not sure).
  # covered (boolean) says whether a roof or the balcony above keeps the rain off.
  enum :growing_method, { pots: "pots", railing_boxes: "railing_boxes", grow_bags: "grow_bags",
                          raised_bed: "raised_bed", in_ground: "in_ground", vertical: "vertical" },
       validate: { allow_nil: true }
  enum :soil_depth, { shallow: "shallow", medium: "medium", deep: "deep" }, validate: { allow_nil: true }
  enum :wind, { sheltered: "sheltered", some_wind: "some_wind", windy: "windy" }, validate: { allow_nil: true }
  enum :water_access, { tap_nearby: "tap_nearby", carry_water: "carry_water" }, validate: { allow_nil: true }

  # The most soil each depth choice gives (cm). A crop fits when its min_depth_cm is not more.
  SOIL_DEPTH_CM = { "shallow" => 20, "medium" => 40, "deep" => 60 }.freeze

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
  # from the city, unless they were given on purpose (e.g. by the seeds or the city drop list)
  before_save :locate_city, if: :city_needs_locating?

  # Typical growing room (m²) per kind of space, used when the gardener skipped the size
  TYPICAL_AREA_M2 = { "windowsill" => 0.5, "balcony" => 4, "terrace" => 8, "garden" => 20, "allotment" => 50 }.freeze

  def indoors?
    windowsill?
  end

  # The room plans are split into. The size is optional, so without it we plan with a typical one.
  def planning_area_m2
    area_m2.presence || TYPICAL_AREA_M2.fetch(kind, 4)
  end

  def soil_depth_cm
    SOIL_DEPTH_CM[soil_depth]
  end

  private

  # Rails has no built-in validation for uploads, so we check the type and size ourselves
  def photo_is_an_image
    return unless photo.attached?

    errors.add(:photo, "must be a JPG, PNG, WEBP or HEIC image") unless photo.content_type.in?(PHOTO_TYPES)
    errors.add(:photo, "must be smaller than 10 MB") if photo.byte_size > PHOTO_MAX_SIZE
  end

  # True when the city changed and no new coordinates came with it.
  # "New coordinates" means a latitude was set to a value: when the city drop list
  # clears it (city typed by hand), we still look the city up.
  def city_needs_locating?
    will_save_change_to_city? && !(will_save_change_to_latitude? && latitude.present?)
  end

  # Finds the city's coordinates (Open-Meteo). Keeps the space saveable if the city isn't found.
  def locate_city
    location = CityLocator.new(city).call
    assign_attributes(location) if location
  end
end
