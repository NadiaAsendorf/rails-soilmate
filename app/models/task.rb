class Task < ApplicationRecord
  belongs_to :plan
  belongs_to :planting
  has_many :guide_steps, dependent: :destroy
  validates :title, presence: true
end
