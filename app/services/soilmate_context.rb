# Describes a gardener and their space in plain text, for AI prompts.
#
#   SoilmateContext.new(space).to_prompt
#   # => "Gardener: Elena. Likes to eat: tomatoes, basil. ..."
#
# Shared by every AI feature (plan generation now, chat and guides later),
# so the AI always gets the same picture of the user.
class SoilmateContext
  # How each set-up choice reads in the prompt
  GROWING_TEXT = {
    "pots" => "pots and planters", "railing_boxes" => "railing boxes", "grow_bags" => "grow bags",
    "raised_bed" => "a raised bed", "in_ground" => "beds in the ground", "vertical" => "vertical / wall planters"
  }.freeze
  SOIL_DEPTH_TEXT = { "shallow" => "shallow soil (less than 20 cm)", "medium" => "medium soil (20 to 40 cm)",
                      "deep" => "deep soil (more than 40 cm)" }.freeze
  WIND_TEXT = { "sheltered" => "a sheltered spot", "some_wind" => "some wind", "windy" => "a very windy spot" }.freeze
  WATER_TEXT = { "tap_nearby" => "a tap or hose nearby", "carry_water" => "water has to be carried there" }.freeze

  def initialize(space, today: Date.today)
    @space = space
    @user = space.user
    @today = today
  end

  def to_prompt
    lines = [gardener_line, space_line, country_line, set_up_line, today_line, away_line, climate_line, cold_line]
    lines.compact.join("\n")
  end

  private

  def today_line
    "Today is #{@today.strftime('%-d %B %Y')}."
  end

  # Away mode: so the AI doesn't plan sowing for days nobody is home
  def away_line
    return nil unless @user.away_dates

    "Away from #{@user.away_from.strftime('%-d %B')} to #{@user.away_until.strftime('%-d %B %Y')} " \
      "(no gardening those days)."
  end

  def gardener_line
    "Gardener: #{@user.first_name.presence || 'unknown'}. " \
      "Likes to eat: #{@user.food_preferences.presence || 'unknown'}. " \
      "Time available: #{time_available}. " \
      "Household: #{household}."
  end

  def space_line
    kind = @space.indoors? ? "windowsill (indoors)" : @space.kind
    line = "Space: \"#{@space.name}\", a #{kind} of #{number(@space.area_m2)} m² in #{@space.city}"
    line += ", facing #{@space.orientation}" if @space.orientation.present?
    "#{line}, with #{sun} of direct sun a day."
  end

  # "Country: Brazil (BR)": helps the AI think of crops people grow there (nil when unknown)
  def country_line
    return nil if @space.region.nil?

    "Country: #{@space.region.name} (#{@space.region.code})."
  end

  # How the user grows. Only the parts they told us; nil when we know nothing.
  def set_up_line
    parts = [growing_text, SOIL_DEPTH_TEXT[@space.soil_depth], covered_text,
             WIND_TEXT[@space.wind], WATER_TEXT[@space.water_access]].compact
    "Set-up: #{parts.join(', ')}." if parts.any?
  end

  def growing_text
    return if @space.growing_methods.empty?

    "grows in #{@space.growing_methods.map { |method| GROWING_TEXT[method] }.join(' and ')}"
  end

  def covered_text
    return nil if @space.covered.nil?

    @space.covered ? "covered (rain doesn't reach the plants)" : "open to the rain"
  end

  # "Climate: southern hemisphere, it is summer there now" (see GrowingSeason)
  def climate_line
    "Climate: #{GrowingSeason.new(latitude: @space.latitude, date: @today).description}."
  end

  # Outdoor space in the cold months: tray crops have to grow inside for now (see IndoorAdvice)
  def cold_line
    return nil if @space.indoors? || !GrowingSeason.new(latitude: @space.latitude, date: @today).cold?

    "It is too cold outside for tender crops now: tray crops (cress, microgreens, pea shoots, mushroom kits) " \
      "grow indoors on a bright windowsill until spring. Say so when you suggest them."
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
