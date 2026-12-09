class Space < ApplicationRecord
  belongs_to :user
  # The country it is in ("BR", "JP"): decides which AI crops are offered and their local months
  belongs_to :region, optional: true
  has_many :plans, dependent: :destroy
  has_many :chats, dependent: :destroy # planning chats for this space

  # A windowsill is the only indoor kind: no frost or wind there (see #indoors?)
  enum :kind, { windowsill: "windowsill", balcony: "balcony", terrace: "terrace",
                garden: "garden", allotment: "allotment" }, validate: true
  enum :orientation, { north: "north", east: "east", south: "south", west: "west" },
       validate: { allow_nil: true }

  # The set-up: how the user grows. All optional (nil = not sure).
  # covered (boolean) says whether a roof or the balcony above keeps the rain off.
  # growing_methods is a list (a Postgres array), because many grow in pots AND a raised bed;
  # an empty list means "not sure".
  GROWING_METHODS = %w[pots railing_boxes grow_bags raised_bed in_ground vertical].freeze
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
  # The two sides (metres), optional: they let My Space draw the space to scale (see #length_and_width)
  validates :length_m, :width_m, numericality: { greater_than: 0, less_than: 1000 }, allow_nil: true
  validate :growing_methods_are_known
  validates :sun_hours_per_day, numericality: { in: 0..24 }, allow_nil: true
  validate :photo_is_an_image

  # The coordinates decide the season and the weather alerts, so look them up
  # from the city, unless they were given on purpose (e.g. by the seeds or the city drop list)
  before_save :locate_city, if: :city_needs_locating?

  # The size and the two sides must agree (see #sync_size_with_sides)
  before_validation :sync_size_with_sides

  # The country picked from the city drop list (hidden fields), or found by CityLocator:
  # saved as the space's region. Not columns, just what the form sends.
  attr_accessor :country_code, :country_name

  before_save :assign_region, if: -> { country_code.present? }

  # Typical growing room (m²) per kind of space, used when the gardener skipped the size
  TYPICAL_AREA_M2 = { "windowsill" => 0.5, "balcony" => 4, "terrace" => 8, "garden" => 20, "allotment" => 50 }.freeze

  # Typical shape per kind (how many times longer than wide), used to draw a space whose sides aren't set
  TYPICAL_SHAPE = { "windowsill" => 4.0, "balcony" => 2.0, "terrace" => 1.5, "garden" => 1.5,
                    "allotment" => 2.0 }.freeze

  def indoors?
    windowsill?
  end

  # The form's checkboxes send a blank value too (so "none ticked" is saved): keep only the real choices
  def growing_methods=(methods)
    super(Array(methods).compact_blank.uniq)
  end

  # e.g. space.grows_in?("raised_bed", "in_ground") is true for pots and a raised bed
  def grows_in?(*methods)
    growing_methods.intersect?(methods)
  end

  # The room plans are split into. The size is optional, so without it we plan with a typical one.
  def planning_area_m2
    area_m2.presence || TYPICAL_AREA_M2.fetch(kind, 4)
  end

  def soil_depth_cm
    SOIL_DEPTH_CM[soil_depth]
  end

  # [length, width] in metres for drawing the space: the saved sides, or else worked out from the size
  # (or the typical size for its kind) with a typical shape, e.g. a 4 m² balcony => [2.8, 1.4]
  def length_and_width
    return [length_m.to_f, width_m.to_f] if length_m.present? && width_m.present?

    ratio = TYPICAL_SHAPE.fetch(kind, 1.6)
    width = Math.sqrt(planning_area_m2.to_f / ratio)
    [(width * ratio).round(1), width.round(1)]
  end

  private

  # New sides set the size (length × width). A new size on its own (e.g. typed in the space form) no longer
  # matches the old sides, so they're forgotten and the drawing works them out from the size again.
  def sync_size_with_sides
    if new_sides?
      self.area_m2 = (length_m * width_m).round(2)
    elsif will_save_change_to_area_m2? && persisted?
      self.length_m = nil
      self.width_m = nil
    end
  end

  def new_sides?
    (will_save_change_to_length_m? || will_save_change_to_width_m?) && length_m.to_f.positive? && width_m.to_f.positive?
  end

  # Rails has no built-in validation for uploads, so we check the type and size ourselves
  def growing_methods_are_known
    unknown = growing_methods - GROWING_METHODS
    errors.add(:growing_methods, "has an unknown choice: #{unknown.join(', ')}") if unknown.any?
  end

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

  # "BR" + "Brazil" -> the Brazil region (created the first time someone in Brazil appears)
  def assign_region
    self.region = Region.for_code(country_code, name: country_name)
  end
end
