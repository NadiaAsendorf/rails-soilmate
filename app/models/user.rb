class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  has_many :spaces, dependent: :destroy
  has_many :plans, through: :spaces
  has_many :chats, dependent: :destroy

  enum :care_style, { daily_ritual: "daily_ritual", weekend_batch: "weekend_batch" },
       validate: { allow_nil: true }

  validates :weekly_minutes, numericality: { only_integer: true, greater_than: 0 }, allow_nil: true
  validates :household_adults, :household_kids,
            numericality: { only_integer: true, greater_than_or_equal_to: 0 }, allow_nil: true
end
