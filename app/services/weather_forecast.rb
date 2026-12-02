# Tomorrow's weather for a place, from Open-Meteo (free, no key).
#
#   WeatherForecast.new(latitude: 52.52, longitude: 13.4).call
#   # => { date: tomorrow, min_temp_c: 1.2, max_temp_c: 16.5, rain_mm: 3.2, wind_kmh: 55.0 }, or nil
#
# Tomorrow's low is roughly tonight's coldest hour (just before sunrise),
# so it's the right number for "frost tonight" alerts.
class WeatherForecast
  DAILY_VALUES = %w[temperature_2m_min temperature_2m_max precipitation_sum wind_speed_10m_max].freeze

  def initialize(latitude:, longitude:)
    @latitude = latitude
    @longitude = longitude
  end

  def call
    return nil if @latitude.nil? || @longitude.nil?

    daily = OpenMeteo.get_json(OpenMeteo::FORECAST_URL, latitude: @latitude, longitude: @longitude,
                                                        daily: DAILY_VALUES.join(","), forecast_days: 2,
                                                        timezone: "auto")["daily"]
    tomorrow(daily)
  rescue OpenMeteo::Error => e
    Rails.logger.warn("WeatherForecast: no forecast (#{e.message})")
    nil
  end

  private

  # Index 1 = tomorrow (index 0 is today)
  def tomorrow(daily)
    return nil unless daily.is_a?(Hash) && Array(daily["time"]).size > 1

    {
      date: Date.parse(daily["time"][1]),
      min_temp_c: daily["temperature_2m_min"][1], max_temp_c: daily["temperature_2m_max"][1],
      rain_mm: daily["precipitation_sum"][1], wind_kmh: daily["wind_speed_10m_max"][1]
    }
  end
end
