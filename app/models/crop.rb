class Crop < ApplicationRecord
  CATEGORIES = %w[veg leafy herb fruit].freeze

  has_many :plantings, dependent: :restrict_with_error

  validates :name, presence: true, uniqueness: true
  validates :category, inclusion: { in: CATEGORIES }, allow_nil: true
  validates :sow_from_month, :sow_to_month, numericality: { in: 1..12 }, allow_nil: true
end
