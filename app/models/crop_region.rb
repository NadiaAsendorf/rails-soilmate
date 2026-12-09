# How a crop grows in one region: the LOCAL planting months (already right for that place:
# no hemisphere shift), days to the first harvest there, and a local tip.
# GrowingSeason uses these months when they exist, and the catalog months otherwise.
class CropRegion < ApplicationRecord
  belongs_to :crop
  belongs_to :region

  validates :crop_id, uniqueness: { scope: :region_id }
  validates :sow_from_month, :sow_to_month, numericality: { in: 1..12 }, allow_nil: true
  validates :days_to_harvest, numericality: { only_integer: true, greater_than: 0 }, allow_nil: true
end
