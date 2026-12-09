# The "congratulations" after logging a harvest: what it saved, with fun comparisons, and this season so far.
# (No gardener levels: they confused people in the popup.)
#
#   HarvestCelebration.new(harvest).call
#   # => { crop_name: "Pea Shoots", weight_g: 80, money_saved_cents: 320, co2_saved_g: 80,
#   #      plastic_saved_g: 12, car_km: 0.5, punnets: 1, total_g: 1250, first: false,
#   #      season: { harvest_g: 900, money_saved_cents: 3600, co2_saved_g: 900, plastic_saved_g: 135 } }
#
# season is the running total of the active plans' harvests (ImpactCalculator's actual, like Impact's
# "This season").
class HarvestCelebration
  # Rough comparisons, so small numbers mean something:
  CAR_CO2_G_PER_KM = 150 # an average petrol car in use
  PUNNET_PLASTIC_G = 15  # one plastic punnet or clamshell for salad, herbs or berries

  def initialize(harvest)
    @harvest = harvest
  end

  def call
    co2 = @harvest.co2_saved_g
    plastic = @harvest.plastic_saved_g
    {
      crop_name: @harvest.planting.crop.name, weight_g: @harvest.weight_g,
      money_saved_cents: @harvest.money_saved_cents, co2_saved_g: co2, plastic_saved_g: plastic,
      car_km: (co2.to_f / CAR_CO2_G_PER_KM).round(1), punnets: (plastic.to_f / PUNNET_PLASTIC_G).round,
      total_g: user_harvests.sum(:weight_g), first: user_harvests.count == 1,
      season: ImpactCalculator.new(user_plans.active.to_a).call[:actual]
    }
  end

  private

  def user_plans
    Plan.joins(:space).where(spaces: { user_id: user_id })
  end

  def user_id
    @harvest.planting.plan.space.user_id
  end

  def user_harvests
    Harvest.joins(planting: { plan: :space }).where(spaces: { user_id: user_id })
  end
end
