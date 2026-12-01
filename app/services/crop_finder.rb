# Finds the crops that CAN grow in a space right now: enough sun and in their
# sowing season. Crops the gardener likes to eat come first.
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

  def sowing_season?(crop)
    from = crop.sow_from_month
    to = crop.sow_to_month
    return true if from.nil? || to.nil?

    month = @today.month
    if from <= to
      month.between?(from, to)
    else
      # The season runs over New Year, e.g. September to February
      month >= from || month <= to
    end
  end

  # "tomatoes, basil" likes the crop "Cherry Tomato"
  def liked?(crop)
    liked_words.any? { |word| crop.name.downcase.include?(word.singularize) }
  end

  def liked_words
    @liked_words ||= @space.user.food_preferences.to_s.downcase.scan(/[a-z]{3,}/)
  end
end
