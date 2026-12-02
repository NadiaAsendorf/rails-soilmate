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

  # Food tags offered in the onboarding (the user can pick several)
  FOOD_OPTIONS = %w[
    tomatoes salads herbs strawberries peppers beans
    courgettes peas radishes carrots spinach chillies
  ].freeze

  validates :weekly_minutes, numericality: { only_integer: true, greater_than: 0 }, allow_nil: true
  validates :household_adults, :household_kids,
            numericality: { only_integer: true, greater_than_or_equal_to: 0 }, allow_nil: true

  # Reads food_preferences ("tomatoes, basil") as a list: ["tomatoes", "basil"].
  # Used to show which food tags are already selected.
  def food_tags
    food_preferences.to_s.split(",").map(&:strip).compact_blank
  end

  # Saves a list of tags as text: ["tomatoes", "basil"] becomes "tomatoes, basil".
  # Blank values are ignored (forms send an empty "" so nothing selected still works).
  def food_tags=(tags)
    self.food_preferences = Array(tags).compact_blank.join(", ")
  end
end
