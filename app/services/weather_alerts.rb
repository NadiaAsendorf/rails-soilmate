# Turns tomorrow's forecast into weather-alert tasks on the space's active plan.
#
#   WeatherAlerts.new(space, WeatherForecast.new(...).call).call # => [created tasks]
#
# Plain rules, no AI: frost below a crop's min_temp_c, heat above its max_temp_c,
# strong wind and heavy rain. Each alert is a task (kind "weather_alert") with
# steps; the bell in the top bar shows a dot while one is pending.
# Running it twice on the same day doesn't add the same alert again.
# The set-up counts too: nothing for a windowsill (indoors), no rain alert when the
# space is covered, and wind alerts start earlier on a very windy spot.
class WeatherAlerts
  STRONG_WIND_KMH = 50
  STRONG_WIND_KMH_WINDY_SPOT = 35 # high floors and rooftops get gusts the forecast doesn't show
  HEAVY_RAIN_MM = 15

  def initialize(space, forecast, today: Date.today)
    @space = space
    @forecast = forecast
    @today = today
    @plan = space.plans.active.first
  end

  def call
    return [] if @plan.nil? || @forecast.nil? || @space.indoors?

    [cold_night, hot_day, strong_wind, heavy_rain].compact.filter_map { |alert| save(alert) }
  end

  private

  # Crops outside: windowsill crops (no planting window, e.g. microgreens) grow indoors. Crops that are
  # finished or died need no warning.
  def plantings
    @plantings ||= @plan.plantings.includes(:crop).reject do |planting|
      planting.done? || planting.died? || planting.crop.sow_from_month.nil?
    end
  end

  # Compare the rounded temperatures: the ones people see in the alert
  def low = @forecast[:min_temp_c].round
  def high = @forecast[:max_temp_c].round

  # "basil and cherry tomato"
  def crop_names(selected)
    selected.map { |planting| planting.crop.name.downcase }.uniq.to_sentence
  end

  def cold_night
    cold = plantings.select { |planting| planting.crop.min_temp_c && low < planting.crop.min_temp_c }
    return nil if cold.empty?

    alert("Cold night ahead", "(#{low} °C): protect your #{crop_names(cold)}",
          due_on: @today, time_of_day: "evening", steps: [
            step("Bring pots inside or against the wall", "Small pots can go inside for the night; " \
                                                          "big ones closer to the house wall, which stays warmer."),
            step("Cover what stays out", "Drape garden fleece, an old sheet or a cardboard box over the plants.",
                 tip: "Take the cover off in the morning so the plants get light.")
          ])
  end

  def hot_day
    hot = plantings.select { |planting| planting.crop.max_temp_c && high > planting.crop.max_temp_c }
    return nil if hot.empty?

    alert("Hot day tomorrow", "(#{high} °C): keep your #{crop_names(hot)} cool",
          due_on: @forecast[:date], time_of_day: "morning", steps: [
            step("Water early", "Water deeply in the early morning, before the heat."),
            step("Give some shade", "At midday, move pots into the shade or hang a light cloth over them.",
                 tip: "Check the soil again in the evening: pots dry out fast in heat.")
          ])
  end

  def strong_wind
    return nil if @forecast[:wind_kmh].to_f < (@space.windy? ? STRONG_WIND_KMH_WINDY_SPOT : STRONG_WIND_KMH)

    alert("Strong wind tomorrow", "(#{@forecast[:wind_kmh].round} km/h): secure your plants",
          due_on: @today, time_of_day: "evening", steps: [
            step("Move tall or light pots", "Put them against the wall or on the floor so they can't tip over."),
            step("Tie up tall stems", "Loosely tie tomatoes, beans and peas to their supports.")
          ])
  end

  def heavy_rain
    return nil if @space.covered? || @forecast[:rain_mm].to_f < HEAVY_RAIN_MM

    alert("Heavy rain tomorrow", "(#{@forecast[:rain_mm].round} mm): you may not need to water",
          due_on: @forecast[:date], time_of_day: "morning", steps: [
            step("Skip watering if the rain reaches them", "Check whether your plants actually get rain. " \
                                                           "Under a roof or a balcony above? Water as usual."),
            step("Check the drainage", "Make sure water can run out of the pots, so the roots don't sit in water.")
          ])
  end

  # key: the start of the title, used to spot an alert that already exists for that day
  def alert(key, details, due_on:, time_of_day:, steps:)
    { key: key, title: "#{key} #{details}", due_on: due_on, time_of_day: time_of_day, steps: steps }
  end

  def step(title, body, tip: nil)
    { title: title, body: body, callout_kind: (tip ? "tip" : nil), callout_text: tip }
  end

  def save(alert)
    existing = @plan.tasks.weather_alert.where(due_on: alert[:due_on]).where("title LIKE ?", "#{alert[:key]}%")
    return nil if existing.exists?

    task = @plan.tasks.create!(kind: "weather_alert", priority: "important", duration_min: 10,
                               title: alert[:title], due_on: alert[:due_on], time_of_day: alert[:time_of_day])
    alert[:steps].each_with_index { |step, index| task.guide_steps.create!(step.merge(position: index + 1)) }
    task
  end
end
