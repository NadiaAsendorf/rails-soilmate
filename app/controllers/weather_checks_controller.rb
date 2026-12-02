# "Check the weather now" on My Space: runs the weather check for one space
# right away (the daily job does the same for everyone).
class WeatherChecksController < ApplicationController
  def create
    space = Space.find(params[:space_id])
    authorize space, :show?

    alerts = WeatherCheck.new(space).call
    message = if alerts.any?
                "#{helpers.pluralize(alerts.size, 'weather alert')} added."
              else
                "no weather worries for your plants."
              end
    redirect_to today_path, notice: "Soilmate checked the forecast: #{message}"
  end
end
