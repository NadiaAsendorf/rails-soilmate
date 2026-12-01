class Harvest < ApplicationRecord
  belongs_to :planting

  validates :harvested_on, presence: true
  validates :weight_g, presence: true, numericality: { only_integer: true, greater_than: 0 }
end
