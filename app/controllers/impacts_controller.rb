class ImpactsController < ApplicationController
  def show
    authorize :impact

    plans = policy_scope(Plan).active
    impact = ImpactCalculator.new(plans).call
    @actual = impact[:actual]
    @expected = impact[:expected]
    @recent_harvests = Harvest.for_plans(plans).includes(planting: :crop)
                              .order(harvested_on: :desc, created_at: :desc).limit(5)

    # For the Forest Glass hero, sheet copy and weekly chart (current space's active plan)
    @space = current_space
    @plan = current_plan
    @report = ImpactReport.new(@plan).call if @plan
  end
end
