# Impact screen: expected yearly impact (stored on the plan) and actual harvests.
class ImpactsController < ApplicationController
  def show
    @space = current_space
    @plan = current_plan
    # Without a plan there is nothing to show yet except a link to make one
    @plan ? authorize(@plan) : skip_authorization
    @report = ImpactReport.new(@plan).call if @plan
  end
end
