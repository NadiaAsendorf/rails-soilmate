# Finds the crops that CAN grow in a space right now: enough sun and in their
# planting season where the space is (see GrowingSeason). Crops the gardener likes to eat come first.
#
#   CropFinder.new(space).call # => [tomato, lettuce, ...]
#
# Used before asking the AI, so the AI can only choose crops that really fit.
class CropFinder
  def initialize(space, today: Date.today)
    @space = space
    @today = today
  end

  def call
    crops = Crop.all.select { |crop| enough_sun?(crop) && sowing_season?(crop) }
    crops.sort_by { |crop| [liked?(crop) ? 0 : 1, crop.name] }
  end

  private

  def enough_sun?(crop)
    return true if @space.sun_hours_per_day.nil? || crop.sun_hours_min.nil?

    crop.sun_hours_min <= @space.sun_hours_per_day
  end

  # Hemisphere and tropics are handled by GrowingSeason
  def sowing_season?(crop)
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
