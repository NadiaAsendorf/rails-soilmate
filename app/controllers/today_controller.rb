# The Today screen: today's care tasks for the active plans of ALL the user's spaces,
# grouped by space (the current space first), so no task hides behind a space switch.
class TodayController < ApplicationController
  def show
    @space = current_space
    # Nothing to authorize until the user has a space: the page then only
    # shows a link to create one.
    @space ? authorize(@space) : skip_authorization
    # Weather card for the current space, also before there is a plan (nil = card left out)
    @weather = WeatherNow.new(latitude: @space.latitude, longitude: @space.longitude).call if @space
    return if active_plans.empty?

    @today = TodayOverview.new(active_plans, away: current_user.away_dates).call
    # Away mode: today's tasks are paused (Today wishes a good trip instead)
    @away = current_user.away_on?(Date.today)
    # Just ticked a missed task (flash), or came from the "missed" notification (param): open the card
    @missed_open = flash[:open] == "missed" || params[:open] == "missed"
    @calendar = TaskCalendar.new(active_plans, from: Date.tomorrow).call # today's tasks are above it
    # A new plan's weeks of care are still on their way (CareTaskPlanJob): the calendar says so and reloads
    @care_pending = active_plans.any?(&:care_pending?)
    @spaces_without_plan = current_user.spaces.where.not(id: active_plans.map(&:space_id)).order(:created_at)
  end
end
