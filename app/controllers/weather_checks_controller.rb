# "Check the weather" runs the weather check right away (the daily job does it every afternoon).
#   POST /weather_check            every space of mine with an active plan (top of My Space)
#   POST /spaces/:space_id/weather_check   one space
class WeatherChecksController < ApplicationController
  def create
    spaces = spaces_to_check
    spaces.each { |space| authorize space, :show? }
    skip_authorization if spaces.empty?

    alerts = spaces.sum { |space| WeatherCheck.new(space).call.size }
    message = if alerts.positive?
                "#{helpers.pluralize(alerts, 'weather alert')} added."
              else
                "no weather worries for your plants."
              end
    redirect_to today_path, notice: "Soilmate checked the forecast: #{message}"
  end

  private

  def spaces_to_check
    return [Space.find(params[:space_id])] if params[:space_id]

    current_user.spaces.where(id: current_user.plans.active.select(:space_id)).to_a
  end
end
