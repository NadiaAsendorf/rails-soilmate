class Crop < ApplicationRecord
  CATEGORIES = %w[veg leafy herb fruit].freeze

  has_many :plantings, dependent: :restrict_with_error

  # What you put in the soil: seeds, young plants from a garden centre, garlic cloves,
  # seed potatoes, or a ready-made grow kit (mushrooms)
  enum :start_with, { seeds: "seeds", young_plants: "young_plants", cloves: "cloves",
                      seed_potatoes: "seed_potatoes", grow_kit: "grow_kit" },
       prefix: true, validate: { allow_nil: true }

  validates :name, presence: true, uniqueness: true
  validates :category, inclusion: { in: CATEGORIES }, allow_nil: true
  validates :sow_from_month, :sow_to_month, numericality: { in: 1..12 }, allow_nil: true
  validates :spacing_cm, :seeds_per_packet, numericality: { only_integer: true, greater_than: 0 }, allow_nil: true

  PHOTO_EXTENSIONS = %w[jpg jpeg png webp].freeze

  # The crop picker shows the catalog in these groups, like a seed shop (in this order).
  # spec/seeds checks that every catalog crop is in one of them.
  GROUPS = {
    "Salads & leaves" => ["Lettuce", "Rocket", "Baby Spinach", "Kale", "Swiss Chard", "Pak Choi"],
    "Herbs" => %w[Basil Chives Coriander Dill Mint Oregano Parsley Rosemary Thyme],
    "Tomatoes, peppers & co" => ["Cherry Tomato", "Sweet Pepper", "Chilli Pepper", "Aubergine", "Snack Cucumber",
                                 "Courgette", "Sweetcorn"],
    "Beans & peas" => ["Bush Beans", "Climbing Beans", "Broad Beans", "Sugar Snap Peas"],
    "Roots & onions" => ["Radish", "Carrot", "Beetroot", "Potato (grow bag)", "Spring Onion", "Garlic"],
    "Berries & fruit" => %w[Strawberries Blueberries Raspberries Rhubarb],
    "Quick trays & kits" => ["Garden Cress", "Microgreens", "Pea Shoots", "Oyster Mushrooms"]
  }.freeze

  # The onboarding food tags (User::FOOD_OPTIONS) and the crops each one means.
  # "herbs" means every herb, so it is matched by category instead (see User#likes?).
  FOOD_TAG_CROPS = {
    "tomatoes" => ["Cherry Tomato"], "salads" => ["Lettuce", "Rocket", "Baby Spinach"],
    "strawberries" => ["Strawberries"], "peppers" => ["Sweet Pepper", "Chilli Pepper"],
    "beans" => ["Bush Beans", "Climbing Beans", "Broad Beans"], "courgettes" => ["Courgette"],
    "peas" => ["Sugar Snap Peas", "Pea Shoots"], "radishes" => ["Radish"], "carrots" => ["Carrot"],
    "spinach" => ["Baby Spinach"], "chillies" => ["Chilli Pepper"]
  }.freeze

  # Every crop by group, in GROUPS order: [["Salads & leaves", [lettuce, ...]], ...] (profile food chips)
  def self.by_group
    order(:name).group_by(&:group).sort_by { |label, _crops| GROUPS.keys.index(label) || GROUPS.size }
  end

  # "Salads & leaves", "Herbs"... ("Other" for a crop not in GROUPS)
  def group
    GROUPS.find { |_label, names| names.include?(name) }&.first || "Other"
  end

  # The area to plant: the wished area, but never more than max_area_m2
  # (tray crops like pea shoots fit in a couple of seed trays)
  def fit_area(area_m2)
    max_area_m2 ? [area_m2.to_f, max_area_m2.to_f].min : area_m2
  end

  # The crop's photo lives at app/assets/images/crops/<name>.<ext>,
  # e.g. "Cherry Tomato" -> "crops/cherry-tomato.jpg". See the README in that folder.
  def photo_filenames
    PHOTO_EXTENSIONS.map { |extension| "crops/#{name.parameterize}.#{extension}" }
  end
end
