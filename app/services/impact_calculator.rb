# Impact of a gardener's plans.
#
#   ImpactCalculator.new(plans).call
#   # => { actual:   { harvest_g: 14_800, money_saved_cents: 9_600, ... },  # active plans' harvests
#   #      expected: { harvest_g: 40_000, money_saved_cents: 20_000, ... }, # active plans' estimates
#   #      all_time: { harvest_g: 22_300, money_saved_cents: 14_100, ... } } # every plan's harvests
#
# "actual" vs "expected" shows how the current plan is going; "all_time" keeps
# counting harvests from archived plans, so a new plan never erases your history.
# Expected numbers come from the plans (filled by PlanEstimates);
# actual numbers are calculated from the logged harvests.
class ImpactCalculator
  def initialize(plans)
    @plans = plans
    @active_plans = plans.select(&:active?)
  end

  def call
    {
      actual: harvest_totals(@active_plans),
      expected: expected_impact,
      all_time: harvest_totals(@plans)
    }
  end

  private

  def harvest_totals(plans)
    harvests = Harvest.for_plans(plans.map(&:id)).includes(planting: :crop)

    {
      harvest_g: harvests.sum(&:weight_g),
      money_saved_cents: harvests.sum(&:money_saved_cents),
      co2_saved_g: harvests.sum(&:co2_saved_g),
      plastic_saved_g: harvests.sum(&:plastic_saved_g)
    }
  end

  def expected_impact
    {
      harvest_g: @active_plans.sum { |plan| plan.estimated_harvest_g.to_i },
      money_saved_cents: @active_plans.sum { |plan| plan.estimated_money_saved_cents.to_i },
      co2_saved_g: @active_plans.sum { |plan| plan.estimated_co2_saved_g.to_i },
      plastic_saved_g: @active_plans.sum { |plan| plan.estimated_plastic_saved_g.to_i }
    }
  end
end
