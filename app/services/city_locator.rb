# Finds a city's coordinates with Open-Meteo's free geocoding.
#
#   CityLocator.new("Berlin").call
#   # => { latitude: 52.52, longitude: 13.41, country_code: "DE", country_name: "Germany" }, or nil
#
# The coordinates decide the season (GrowingSeason) and the weather alerts; the country is the
# space's region (which AI crops grow there).
class CityLocator
  def initialize(city)
    @city = city.to_s.strip
  end

  def call
    return nil if @city.blank?

    result = OpenMeteo.get_json(OpenMeteo::GEOCODING_URL, name: @city, count: 1, language: "en", format: "json")
    first = Array(result["results"]).first
    return nil if first.nil?

    { latitude: first["latitude"], longitude: first["longitude"],
      country_code: first["country_code"], country_name: first["country"] }
  rescue OpenMeteo::Error => e
    Rails.logger.warn("CityLocator: couldn't find #{@city} (#{e.message})")
    nil
  end
end
