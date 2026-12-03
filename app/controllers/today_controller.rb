# The Today screen: today's care tasks for the active plans of ALL the user's spaces,
# grouped by space (the current space first), so no task hides behind a space switch.
class TodayController < ApplicationController
  def show
    @space = current_space
    # Nothing to authorize until the user has a space: the page then only
    # shows a link to create one.
    @space ? authorize(@space) : skip_authorization
    return if active_plans.empty?

    @today = TodayOverview.new(active_plans).call
    @calendar = TaskCalendar.new(active_plans, from: Date.tomorrow).call # today's tasks are above it
    @spaces_without_plan = current_user.spaces.where.not(id: active_plans.map(&:space_id)).order(:created_at)
  end
end
