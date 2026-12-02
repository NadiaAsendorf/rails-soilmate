# Describes a gardener and their space in plain text, for AI prompts.
#
#   SoilmateContext.new(space).to_prompt
#   # => "Gardener: Elena. Likes to eat: tomatoes, basil. ..."
#
# Shared by every AI feature (plan generation now, chat and guides later),
# so the AI always gets the same picture of the user.
class SoilmateContext
  def initialize(space, today: Date.today)
    @space = space
    @user = space.user
    @today = today
  end

  def to_prompt
    [gardener_line, space_line, "Today is #{@today.strftime('%-d %B %Y')}.", climate_line].join("\n")
  end

  private

  def gardener_line
    "Gardener: #{@user.first_name.presence || 'unknown'}. " \
      "Likes to eat: #{@user.food_preferences.presence || 'unknown'}. " \
      "Time available: #{time_available}. " \
      "Household: #{household}."
  end

  def space_line
    line = "Space: \"#{@space.name}\", a #{@space.kind} of #{number(@space.area_m2)} m² in #{@space.city}"
    line += ", facing #{@space.orientation}" if @space.orientation.present?
    "#{line}, with #{sun} of direct sun a day."
  end

  # "Climate: southern hemisphere, it is summer there now" (see GrowingSeason)
  def climate_line
    "Climate: #{GrowingSeason.new(latitude: @space.latitude, date: @today).description}."
  end

  def time_available
    return "unknown" if @user.weekly_minutes.blank?

    text = "#{@user.weekly_minutes} minutes a week"
    text += " (care style: #{@user.care_style.humanize.downcase})" if @user.care_style.present?
    text
  end

  def household
    adults = @user.household_adults.to_i
    kids = @user.household_kids.to_i
    return "unknown" if adults.zero? && kids.zero?

    "#{adults} #{'adult'.pluralize(adults)} and #{kids} #{'kid'.pluralize(kids)}"
  end

  def sun
    return "an unknown number of hours" if @space.sun_hours_per_day.blank?

    "about #{number(@space.sun_hours_per_day)} hours"
  end

  # 6.0 => "6", 6.5 => "6.5"
  def number(value)
    return "unknown" if value.blank?

    (value % 1).zero? ? value.to_i.to_s : value.to_f.to_s
  end
end
