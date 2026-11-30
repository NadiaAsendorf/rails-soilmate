class Harvest < ApplicationRecord
  belongs_to :planting
  validates :weight_g, presence: true
end
