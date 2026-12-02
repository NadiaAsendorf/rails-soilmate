# Runs every day (see config/recurring.yml): checks tomorrow's weather for each
# space with an active plan and adds weather alerts (frost, heat, wind, rain).
class WeatherCheckJob < ApplicationJob
  queue_as :default

  def perform
    Space.where(id: Plan.active.select(:space_id)).find_each do |space|
      WeatherCheck.new(space).call
    end
  end
end
