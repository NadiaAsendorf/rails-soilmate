class Planting < ApplicationRecord
  belongs_to :plan
  belongs_to :crop
  has_many :tasks, dependent: :destroy
  has_many :harvests, dependent: :destroy
  has_many :chats, dependent: :destroy
end
