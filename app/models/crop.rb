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

  # The crop's photo lives at app/assets/images/crops/<name>.<ext>,
  # e.g. "Cherry Tomato" -> "crops/cherry-tomato.jpg". See the README in that folder.
  def photo_filenames
    PHOTO_EXTENSIONS.map { |extension| "crops/#{name.parameterize}.#{extension}" }
  end
end
