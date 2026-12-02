# A tiny client for the free Open-Meteo APIs (weather forecast and city lookup).
# No API key needed. Every problem (network, timeout, bad answer) becomes
# OpenMeteo::Error, so callers only have to rescue one thing.
#
#   OpenMeteo.get_json(OpenMeteo::FORECAST_URL, latitude: 52.5, longitude: 13.4)
module OpenMeteo
  class Error < StandardError; end

  FORECAST_URL = "https://api.open-meteo.com/v1/forecast".freeze
  GEOCODING_URL = "https://geocoding-api.open-meteo.com/v1/search".freeze
  TIMEOUT_SECONDS = 5

  def self.get_json(url, params)
    uri = URI(url)
    uri.query = URI.encode_www_form(params)
    options = { use_ssl: true, open_timeout: TIMEOUT_SECONDS, read_timeout: TIMEOUT_SECONDS }
    response = Net::HTTP.start(uri.host, uri.port, **options) { |http| http.get(uri.request_uri) }
    raise Error, "Open-Meteo answered #{response.code}" unless response.is_a?(Net::HTTPSuccess)

    JSON.parse(response.body)
  rescue SocketError, SystemCallError, Timeout::Error, OpenSSL::SSL::SSLError, JSON::ParserError => e
    raise Error, "#{e.class}: #{e.message}"
  end
end
