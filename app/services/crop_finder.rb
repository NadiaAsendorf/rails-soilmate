# Finds the crops that CAN grow in a space right now: enough sun, enough soil depth and in their
# planting season where the space is (see GrowingSeason). Crops the gardener likes to eat come first.
# On a windowsill (indoors) only herbs, leafy greens and any-time crops (mushroom kits) fit, and it is
# warm enough in any month. Garden-only crops (sweetcorn, raspberries, rhubarb) need a garden, an
# allotment, or a raised bed / ground bed.
#
#   CropFinder.new(space).call # => [tomato, lettuce, ...]
#
# Used before asking the AI, so the AI can only choose crops that really fit.
class CropFinder
  # Where garden-only crops fit: these kinds of space, or these growing methods anywhere
  GROUND_KINDS = %w[garden allotment].freeze
  GROUND_METHODS = %w[raised_bed in_ground].freeze

  def initialize(space, today: Date.today)
    @space = space
    @today = today
  end

  def call
    crops = Crop.all.select do |crop|
      enough_sun?(crop) && deep_enough?(crop) && fits_indoors?(crop) && fits_garden_only?(crop) &&
        sowing_season?(crop)
    end
    crops.sort_by { |crop| [liked?(crop) ? 0 : 1, crop.name] }
  end

  private

  def enough_sun?(crop)
    return true if @space.sun_hours_per_day.nil? || crop.sun_hours_min.nil?

    crop.sun_hours_min <= @space.sun_hours_per_day
  end

  def deep_enough?(crop)
    return true if @space.soil_depth_cm.nil? || crop.min_depth_cm.nil?

    crop.min_depth_cm <= @space.soil_depth_cm
  end

  def fits_indoors?(crop)
    !@space.indoors? || crop.category.in?(%w[herb leafy]) || crop.sow_from_month.nil?
  end

  def fits_garden_only?(crop)
    !crop.garden_only? || @space.kind.in?(GROUND_KINDS) || @space.growing_method.in?(GROUND_METHODS)
  end

  # Hemisphere and tropics are handled by GrowingSeason. Indoors any month works.
  def sowing_season?(crop)
    return true if @space.indoors?

    @season ||= GrowingSeason.new(latitude: @space.latitude, date: @today)
    @season.plantable?(crop)
  end

  # "tomatoes, basil" likes the crop "Cherry Tomato"
  def liked?(crop)
    liked_words.any? { |word| crop.name.downcase.include?(word.singularize) }
  end

  def liked_words
    @liked_words ||= @space.user.food_preferences.to_s.downcase.scan(/[a-z]{3,}/)
  end
end
