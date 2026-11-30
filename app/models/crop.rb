class Crop < ApplicationRecord
  has_many :plantings
  validates :name, presence: true
end
