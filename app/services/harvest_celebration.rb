# The "thank you" after logging a harvest: what it saved, with fun comparisons, and the
# gardener's level by everything picked so far.
#
#   HarvestCelebration.new(harvest).call
#   # => { crop_name: "Pea Shoots", weight_g: 80, money_saved_cents: 320, co2_saved_g: 80,
#   #      plastic_saved_g: 12, car_km: 0.5, punnets: 1, total_g: 1250, first: false,
#   #      level: { name: "Sprout", next_name: "Gardener", next_at_g: 2000, percent: 50 },
#   #      level_up: false }
class HarvestCelebration
  # Levels by grams picked in total (all plans and spaces), lowest first
  LEVELS = [
    [0, "Seedling"], [500, "Sprout"], [2_000, "Gardener"], [5_000, "Green Thumb"],
    [10_000, "Harvest Hero"], [25_000, "Master Grower"]
  ].freeze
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
      total_g: total_g, first: user_harvests.count == 1,
      level: level_for(total_g), level_up: level_for(total_g)[:name] != level_for(total_g - @harvest.weight_g)[:name]
    }
  end

  private

  def user_harvests
    Harvest.joins(planting: { plan: :space }).where(spaces: { user_id: @harvest.planting.plan.space.user_id })
  end

  def total_g
    @total_g ||= user_harvests.sum(:weight_g)
  end

  # The level reached with these grams, and how far it is to the next one (0-100)
  def level_for(grams)
    index = LEVELS.rindex { |min_g, _name| grams >= min_g }
    min_g, name = LEVELS[index]
    next_at_g, next_name = LEVELS[index + 1]
    percent = next_at_g ? ((grams - min_g) * 100 / (next_at_g - min_g)).clamp(0, 100) : 100
    { name: name, next_name: next_name, next_at_g: next_at_g, percent: percent }
  end
end
