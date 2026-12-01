# Compares what a set of plans was expected to achieve with what was actually harvested.
#
#   ImpactCalculator.new(plans).call
#   # => { actual:   { harvest_g: 14_800, money_saved_cents: 9_600, ... },
#   #      expected: { harvest_g: 40_000, money_saved_cents: 20_000, ... } }
#
# Expected numbers come from the plans (filled by PlanEstimates);
# actual numbers are calculated from the logged harvests.
class ImpactCalculator
  def initialize(plans)
    @plans = plans
  end

  def call
    { actual: actual_impact, expected: expected_impact }
  end

  private

  def actual_impact
    harvests = Harvest.for_plans(@plans).includes(planting: :crop)

    {
      harvest_g: harvests.sum(&:weight_g),
      money_saved_cents: harvests.sum(&:money_saved_cents),
      co2_saved_g: harvests.sum(&:co2_saved_g),
      plastic_saved_g: harvests.sum(&:plastic_saved_g)
    }
  end

  def expected_impact
    {
      harvest_g: @plans.sum { |plan| plan.estimated_harvest_g.to_i },
      money_saved_cents: @plans.sum { |plan| plan.estimated_money_saved_cents.to_i },
      co2_saved_g: @plans.sum { |plan| plan.estimated_co2_saved_g.to_i },
      plastic_saved_g: @plans.sum { |plan| plan.estimated_plastic_saved_g.to_i }
    }
  end
end
