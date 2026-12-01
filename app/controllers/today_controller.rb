# The Today screen: today's care tasks for the user's active plan.
class TodayController < ApplicationController
  def show
    @space = current_space
    @plan = current_plan
    # Nothing to authorize until the user has a space: the page then only
    # shows a link to create one.
    @space ? authorize(@space) : skip_authorization
    @today = TodayOverview.new(@plan).call if @plan
  end
end
