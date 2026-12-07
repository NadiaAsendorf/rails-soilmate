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

  # Rules for a secure password. The only place they are written: the validation below
  # uses them, and the checklist under the password fields shows them (components/password_rules).
  # Each pattern also works in JavaScript, so the checklist can tick the rules as the user types.
  PASSWORD_RULES = [
    { pattern: /.{8,}/, text: "At least 8 characters" },
    { pattern: /[a-z]/, text: "One lowercase letter" },
    { pattern: /[A-Z]/, text: "One uppercase letter" },
    { pattern: /[0-9]/, text: "One number" },
    { pattern: /[^A-Za-z0-9]/, text: "One symbol (e.g. ! ? @ #)" }
  ].freeze

  validate :password_follows_rules
  validate :away_dates_make_sense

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

  # Does this crop match the food the user likes? A crop name (picked on the profile) means exactly
  # that crop; onboarding tags use Crop::FOOD_TAG_CROPS ("tomatoes" => Cherry Tomato, "herbs" => every
  # herb); any other text matches word by word ("kale" => Kale, "tomatoes and salad" => Cherry Tomato).
  def likes?(crop)
    food_tags.any? { |tag| food_tag_means?(tag.downcase, crop) }
  end

  # The profile's food picker: crop chips (liked_crops) plus a text field for anything else (other_food).
  # Both are saved together in food_preferences, e.g. "Basil, Cherry Tomato, pumpkins".
  attr_writer :liked_crops, :other_food

  before_validation :combine_food_choices, if: -> { @liked_crops || @other_food }

  # What isn't a catalog crop or an onboarding tag, for the "Anything else?" field
  def other_food
    @other_food || food_tags.reject { |tag| catalog_name?(tag.downcase) || tag.downcase.in?(FOOD_OPTIONS) }.join(", ")
  end

  # Away mode: travelling from away_from to away_until, both days included (nil = not going away)
  def away_dates
    away_from..away_until if away_from && away_until
  end

  def away_on?(date)
    away_dates&.cover?(date) || false
  end

  private

  def away_dates_make_sense
    return if away_from.nil? && away_until.nil?

    if away_from.nil? || away_until.nil?
      errors.add(:base, "Pick the day you leave and the day you're back")
    elsif away_until < away_from
      errors.add(:away_until, "must be on or after the day you leave")
    end
  end

  def food_tag_means?(tag, crop)
    return tag == crop.name.downcase if catalog_name?(tag)
    return crop.category == "herb" if tag == "herbs"
    return true if Crop::FOOD_TAG_CROPS.fetch(tag, []).include?(crop.name)

    tag.scan(/[a-z]{3,}/).any? { |word| crop.name.downcase.include?(word.singularize) }
  end

  def catalog_name?(tag)
    Crop::GROUPS.values.flatten.map(&:downcase).include?(tag)
  end

  def combine_food_choices
    self.food_preferences = [*Array(@liked_crops).compact_blank, @other_food.to_s.strip.presence].compact.join(", ")
  end

  # Checks a new password against PASSWORD_RULES and lists what is missing, e.g.
  # "needs one uppercase letter and one number".
  # Only runs when a password is being set (sign up, reset, change), not on every save.
  def password_follows_rules
    return if password.blank?

    missing = PASSWORD_RULES.reject { |rule| password.match?(rule[:pattern]) }
    return if missing.empty?

    errors.add(:password, "needs #{missing.map { |rule| rule[:text].downcase }.to_sentence}")
  end
end
