# A crop the AI proposes that isn't in our catalog yet (e.g. "Malabar Spinach" in Brazil).
# Not a database table: it checks the AI's values against sensible ranges, so a made-up number
# never reaches a plan. It lives in the proposal JSON (messages.proposal["new_crops"]) until the
# gardener approves the plan; then CropCreator saves it as a Crop (pending review) + CropRegion.
#
#   suggestion = CropSuggestion.new(ai_hash)
#   suggestion.valid?            # every value in range?
#   suggestion.to_h              # back to a hash, for the proposal JSON
#   suggestion.crop_attributes   # => { name:, category:, ... } for Crop.create!
#   suggestion.region_attributes # => { sow_from_month:, ... } for the CropRegion (local months)
class CropSuggestion
  include ActiveModel::Model
  include ActiveModel::Attributes

  attribute :name, :string
  attribute :local_name, :string # the name where the gardener lives, e.g. "Bertalha"
  attribute :category, :string
  attribute :area_m2, :float
  attribute :sun_hours_min, :decimal
  attribute :sow_from_month, :integer # LOCAL months (already right for the gardener's region)
  attribute :sow_to_month, :integer
  attribute :days_to_harvest, :integer
  attribute :min_temp_c, :integer
  attribute :max_temp_c, :integer
  attribute :min_depth_cm, :integer
  attribute :spacing_cm, :integer
  attribute :yield_g_per_m2, :integer
  attribute :price_cents_per_kg, :integer
  attribute :start_with, :string
  attribute :care_tip, :string
  attribute :watch_out, :string
  attribute :ready_sign, :string
  attribute :local_tip, :string

  START_WITH = %w[seeds young_plants cloves seed_potatoes].freeze

  # The shape the AI answers in (PlanningInstructions::ANSWER_SCHEMA, new_crops).
  # Months are LOCAL months; null = any time of the year.
  SCHEMA = {
    type: "object",
    properties: {
      name: { type: "string" }, local_name: { type: "string" },
      category: { type: "string", enum: Crop::CATEGORIES }, area_m2: { type: "number" },
      sun_hours_min: { type: "number" },
      sow_from_month: { type: %w[integer null] }, sow_to_month: { type: %w[integer null] },
      days_to_harvest: { type: "integer" }, min_temp_c: { type: "integer" }, max_temp_c: { type: "integer" },
      min_depth_cm: { type: "integer" }, spacing_cm: { type: "integer" },
      yield_g_per_m2: { type: "integer" }, price_cents_per_kg: { type: "integer" },
      start_with: { type: "string", enum: START_WITH },
      care_tip: { type: "string" }, watch_out: { type: "string" }, ready_sign: { type: "string" },
      local_tip: { type: "string" }
    },
    required: %w[name local_name category area_m2 sun_hours_min sow_from_month sow_to_month days_to_harvest
                 min_temp_c max_temp_c min_depth_cm spacing_cm yield_g_per_m2 price_cents_per_kg start_with
                 care_tip watch_out ready_sign local_tip],
    additionalProperties: false
  }.freeze

  validates :name, length: { in: 2..40 }, format: { with: /\A[\p{L} ()'-]+\z/ }
  validates :category, inclusion: { in: Crop::CATEGORIES }
  validates :start_with, inclusion: { in: START_WITH }
  validates :sun_hours_min, numericality: { in: 0..12 }
  validates :sow_from_month, :sow_to_month, numericality: { in: 1..12 }, allow_nil: true
  validates :days_to_harvest, numericality: { in: 7..365 }
  validates :min_temp_c, numericality: { in: -20..25 }
  validates :max_temp_c, numericality: { in: 15..45 }
  validates :min_depth_cm, numericality: { in: 5..100 }
  validates :spacing_cm, numericality: { in: 2..200 }
  validates :yield_g_per_m2, numericality: { in: 100..20_000 }
  validates :price_cents_per_kg, numericality: { in: 50..10_000 }

  # Only the fields we know; anything else the AI sends is ignored
  def initialize(values = {})
    known = values.to_h.stringify_keys.slice(*self.class.attribute_names)
    super(known)
    self.name = name.to_s.squish.split.map(&:capitalize).join(" ") # " malabar  spinach " -> "Malabar Spinach"
  end

  # The valid suggestions in what the AI sent (new_crops), in order
  def self.valid_list(list)
    Array(list).map { |values| new(values) }.select(&:valid?)
  end

  # Already in our catalog (under the same name)? Then we use that crop instead
  def known?
    Crop.exists?(["LOWER(name) = ?", name.downcase])
  end

  # Like Crop#fit_area: new crops have no size limit
  def fit_area(area_m2) = area_m2

  def to_h
    attributes.compact
  end

  # The crop itself. Sowing months are the local ones too, so the crop isn't mistaken for an
  # any-time tray crop; GrowingSeason uses the CropRegion months in the region anyway.
  def crop_attributes
    attributes.symbolize_keys.slice(:name, :category, :sun_hours_min, :sow_from_month, :sow_to_month,
                                    :days_to_harvest, :min_temp_c, :max_temp_c, :min_depth_cm, :spacing_cm,
                                    :yield_g_per_m2, :price_cents_per_kg, :start_with, :care_tip,
                                    :watch_out, :ready_sign)
  end

  # How it grows in the gardener's region (CropRegion)
  def region_attributes
    attributes.symbolize_keys.slice(:sow_from_month, :sow_to_month, :days_to_harvest, :local_tip)
  end
end
