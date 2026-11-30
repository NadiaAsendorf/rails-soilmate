class Plan < ApplicationRecord
  belongs_to :user
  has_many :plantings, dependent: :destroy
  has_many :tasks, dependent: :destroy
  validates :title, presence: true
end
