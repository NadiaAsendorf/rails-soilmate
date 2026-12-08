require "net/http"

# Finds cities anywhere in the world as the user types, using Open-Meteo's free
# geocoding API (no API key needed). Also gives each city's coordinates, which the
# weather alerts need.
#
#   CitySearch.new("Lisb").call
#   # => [{ label: "Lisbon, Lisbon District, Portugal", city: "Lisbon, Portugal",
#   #       latitude: 38.72, longitude: -9.14 }, ...]
class CitySearch
  API_URL = "https://geocoding-api.open-meteo.com/v1/search".freeze
  MIN_LETTERS = 2 # don't search for a single letter
  MAX_RESULTS = 8

  def initialize(query)
    @query = query.to_s.strip
  end

  # Returns a list of cities (hashes). Returns [] when nothing matches or the API is down,
  # so the form keeps working: the user can still type the city by hand.
  def call
    return [] if @query.length < MIN_LETTERS

    results.map { |place| to_city(place) }
  rescue StandardError => e
    Rails.logger.warn("CitySearch failed: #{e.message}")
    []
  end

  private

  # Asks the API and returns its list of places (empty when there are none)
  def results
    uri = URI(API_URL)
    uri.query = URI.encode_www_form(name: @query, count: MAX_RESULTS, language: "en", format: "json")
    response = Net::HTTP.get_response(uri)
    return [] unless response.is_a?(Net::HTTPSuccess)

    JSON.parse(response.body).fetch("results", [])
  end

  # Turns one place from the API into what our form needs:
  # label = what the list shows, city = what we save on the space
  def to_city(place)
    {
      label: [place["name"], place["admin1"], place["country"]].compact_blank.uniq.join(", "),
      city: [place["name"], place["country"]].compact_blank.join(", "),
      latitude: place["latitude"],
      longitude: place["longitude"],
      country_code: place["country_code"], # "PT": the space's region
      country_name: place["country"]
    }
  end
end
