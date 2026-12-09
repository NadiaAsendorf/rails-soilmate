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
    crops = Crop.offered_for(@space).includes(:crop_regions).select { |crop| reason_against(crop).nil? }
    crops.sort_by { |crop| [liked?(crop) ? 0 : 1, crop.name] }
  end

  # Why this crop can't be planted in this space now, short enough for a chip
  # ("needs 6 h of sun", "plant Mar–Jun"), or nil when it fits. Used by the crop picker.
  def reason_against(crop)
    return "needs a garden bed" unless fits_garden_only?(crop)
    return "not for indoors" unless fits_indoors?(crop)
    return "needs #{format_number(crop.sun_hours_min)} h of sun" unless enough_sun?(crop)
    return "needs #{crop.min_depth_cm} cm of soil" unless deep_enough?(crop)
    return "plant #{season.window_text(crop)}" unless sowing_season?(crop)

    nil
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
    !crop.garden_only? || @space.kind.in?(GROUND_KINDS) || @space.grows_in?(*GROUND_METHODS)
  end

  # Hemisphere and tropics are handled by GrowingSeason. Indoors any month works.
  def sowing_season?(crop)
    @space.indoors? || season.plantable?(crop)
  end

  def season
    @season ||= GrowingSeason.new(latitude: @space.latitude, date: @today, region: @space.region)
  end

  # 6.0 => "6", 5.5 => "5.5"
  def format_number(value)
    (value % 1).zero? ? value.to_i.to_s : value.to_s
  end

  # Food the gardener said they like comes first (User#likes?)
  def liked?(crop)
    @space.user.likes?(crop)
  end
end
