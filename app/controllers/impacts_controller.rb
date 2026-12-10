class ImpactsController < ApplicationController
  def show
    authorize :impact

    plans = policy_scope(Plan) # all of them: archived plans still count in all-time totals
    impact = ImpactCalculator.new(plans).call
    # @by_space: each space on its own, in a fold (only shown with several)
    @actual, @expected, @all_time, @by_space = impact.values_at(:actual, :expected, :all_time, :by_space)
    @recent_harvests = recent_harvests(plans)

    # For the Forest Glass hero and sheet copy (current space's active plan); the monthly chart counts
    # every plan, like All time
    @space = current_space
    @plan = current_plan
    @report = ImpactReport.new(plans).call if @plan
  end

  private

  def recent_harvests(plans)
    Harvest.for_plans(plans).includes(planting: :crop).order(harvested_on: :desc, created_at: :desc).limit(5)
  end
end
