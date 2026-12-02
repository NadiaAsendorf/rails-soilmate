# Checks tomorrow's weather for one space and adds alerts for its crops.
#
#   WeatherCheck.new(space).call # => [created alert tasks]
#
# Finds the space's location first if it doesn't have one (older spaces).
# Used by the daily WeatherCheckJob and by the "Check the weather now" button.
class WeatherCheck
  def initialize(space)
    @space = space
  end

  def call
    locate_space if @space.latitude.nil? || @space.longitude.nil?
    forecast = WeatherForecast.new(latitude: @space.latitude, longitude: @space.longitude).call
    WeatherAlerts.new(@space, forecast).call
  end

  private

  def locate_space
    location = CityLocator.new(@space.city).call
    @space.update_columns(location) if location # just the coordinates, no callbacks
  end
end
