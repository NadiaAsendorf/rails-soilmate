class Chat < ApplicationRecord
  belongs_to :user
  belongs_to :planting, optional: true
  has_many :messages, dependent: :destroy
end
