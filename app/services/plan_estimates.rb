# Calculates the expected yearly impact of a plan from its plantings and crop data.
#
#   PlanEstimates.new(plan).call
#   # => { estimated_harvest_g: 7000, estimated_money_saved_cents: 9400, ... }
#
# Used by PlanGenerator (and later by the AI version) so the numbers are always
# calculated the same way, whoever picked the crops.
class PlanEstimates
  # Rough yearly vegetable consumption per person (about 80 kg in Germany).
  YEARLY_VEG_PER_PERSON_G = 80_000

  # Expected harvest of one planting: area × yield per m² (also used by PlantingOverview)
  def self.harvest_g(planting)
    (planting.area_m2.to_f * planting.crop.yield_g_per_m2.to_i).round
  end

  def initialize(plan)
    @plan = plan
  end

  def call
    {
      estimated_harvest_g: total_harvest_g,
      estimated_money_saved_cents: total_per_kg(:price_cents_per_kg),
      estimated_co2_saved_g: total_per_kg(:co2_g_per_kg),
      estimated_plastic_saved_g: total_per_kg(:plastic_g_per_kg),
      estimated_veg_share_percent: veg_share_percent
    }
  end

  private

  def total_harvest_g
    @plan.plantings.sum { |planting| harvest_g(planting) }
  end

  def harvest_g(planting)
    self.class.harvest_g(planting)
  end

  # Crop factors are "per kg", e.g. price_cents_per_kg, so divide grams by 1000
  def total_per_kg(crop_factor)
    @plan.plantings.sum do |planting|
      (harvest_g(planting) * planting.crop.public_send(crop_factor).to_i / 1000.0).round
    end
  end

  def veg_share_percent
    yearly_need_g = household_size * YEARLY_VEG_PER_PERSON_G
    (total_harvest_g * 100.0 / yearly_need_g).round
  end

  def household_size
    user = @plan.space.user
    people = user.household_adults.to_i + user.household_kids.to_i
    [people, 1].max
  end
end
