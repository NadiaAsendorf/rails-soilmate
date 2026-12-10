class Harvest < ApplicationRecord
  belongs_to :planting

  validates :harvested_on, presence: true
  # More than any one picking (100 kg); also keeps typos like 1000000000000000 out of the 4-byte column,
  # which used to crash the save instead of showing a form error
  MAX_WEIGHT_G = 100_000

  validates :weight_g, presence: true,
                       numericality: { only_integer: true, greater_than: 0, less_than_or_equal_to: MAX_WEIGHT_G }

  scope :for_plans, ->(plans) { joins(:planting).where(plantings: { plan_id: plans }) }

  # What this harvest would have cost at the shop
  def money_saved_cents
    per_kg(planting.crop.price_cents_per_kg)
  end

  def co2_saved_g
    per_kg(planting.crop.co2_g_per_kg)
  end

  def plastic_saved_g
    per_kg(planting.crop.plastic_g_per_kg)
  end

  private

  # Crop factors are "per kg", so divide the grams by 1000
  def per_kg(crop_factor)
    (weight_g.to_i * crop_factor.to_i / 1000.0).round
  end
end
