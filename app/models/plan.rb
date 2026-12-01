class Plan < ApplicationRecord
  belongs_to :space
  has_one :user, through: :space
  has_many :plantings, dependent: :destroy
  has_many :tasks, dependent: :destroy
  has_many :chats, dependent: :nullify # keep the planning conversation if the plan is deleted
  has_many :harvests, through: :plantings

  enum :status, { active: "active", archived: "archived" }, default: "active", validate: true

  validates :title, presence: true
end
