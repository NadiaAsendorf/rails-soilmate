# The weather right now and today's forecast, for the weather card on Today
# (like the iPhone Weather app). From Open-Meteo, free and without a key.
#
#   WeatherNow.new(latitude: 52.52, longitude: 13.4).call
#   # => { temp_c: 12, condition: "Partly cloudy", icon: :cloud_sun, code: 2, high_c: 15, low_c: 6,
#   #      rain_chance: 40, day: true }
#   # or nil when there are no coordinates or Open-Meteo can't be reached.
#
# The answer is kept for 30 minutes (Rails.cache), so the page doesn't wait for Open-Meteo
# on every visit. WeatherForecast (tomorrow) is the one the weather alerts use.
class WeatherNow
  CACHE_FOR = 30.minutes
  DAILY_VALUES = %w[temperature_2m_max temperature_2m_min precipitation_probability_max].freeze

  # Open-Meteo sends a "weather code" (WMO). Each range of codes becomes a word and an icon.
  CONDITIONS = [
    [0..0, "Clear", :sun],
    [1..2, "Partly cloudy", :cloud_sun],
    [3..3, "Cloudy", :cloud],
    [45..48, "Fog", :fog],
    [51..57, "Drizzle", :rain],
    [61..67, "Rain", :rain],
    [71..77, "Snow", :snow],
    [80..82, "Showers", :rain],
    [85..86, "Snow showers", :snow],
    [95..99, "Thunderstorm", :storm]
  ].freeze

  # [word, icon] for a weather code, e.g. 61 -> ["Rain", :rain]
  def self.condition_for(code)
    match = CONDITIONS.find { |codes, _word, _icon| codes.cover?(code.to_i) }
    match ? match.drop(1) : ["Cloudy", :cloud]
  end

  def initialize(latitude:, longitude:)
    @latitude = latitude
    @longitude = longitude
  end

  def call
    return nil if @latitude.nil? || @longitude.nil?

    Rails.cache.fetch(["weather_now", @latitude.round(2), @longitude.round(2)], expires_in: CACHE_FOR) do
      summary(fetch_answer)
    end
  # Can't be reached (OpenMeteo::Error) or answered something we don't understand (missing keys or
  # values): no weather card, but the page still works
  rescue OpenMeteo::Error, KeyError, NoMethodError => e
    Rails.logger.warn("WeatherNow: no weather (#{e.message})")
    nil
  end

  private

  # Asks Open-Meteo for the weather now and today's forecast, in the place's own time zone
  def fetch_answer
    OpenMeteo.get_json(OpenMeteo::FORECAST_URL, latitude: @latitude, longitude: @longitude,
                                                current: "temperature_2m,weather_code,is_day",
                                                daily: DAILY_VALUES.join(","), forecast_days: 1,
                                                timezone: "auto")
  end

  # Turns Open-Meteo's answer into what the weather card shows (index 0 = today)
  def summary(answer)
    current = answer.fetch("current")
    today = answer.fetch("daily")
    condition, icon = self.class.condition_for(current.fetch("weather_code"))

    { temp_c: current.fetch("temperature_2m").round, condition: condition, icon: icon,
      code: current.fetch("weather_code").to_i, # the WMO code (the live garden tells drizzle from a downpour)
      high_c: today.fetch("temperature_2m_max")[0].round, low_c: today.fetch("temperature_2m_min")[0].round,
      rain_chance: today.fetch("precipitation_probability_max")[0].to_i,
      day: current.fetch("is_day", 1) != 0 } # false once the sun has set there (the live garden's night sky)
  end
end
