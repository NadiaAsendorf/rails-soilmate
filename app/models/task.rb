class Task < ApplicationRecord
  # Waterings and weather alerts only matter on their own day: today's watering replaces
  # yesterday's, and an old frost warning is out of date. They never count as missed.
  SAME_DAY_KINDS = %w[watering weather_alert].freeze
  MISSED_DAYS = 7 # how far back Today looks for missed tasks
  SUPPLIES_TITLE = "Get your seeds and supplies".freeze # a new plan's first task (StartTasks)

  belongs_to :plan
  belongs_to :planting, optional: true
  has_many :guide_steps, -> { order(:position) }, dependent: :destroy

  enum :status, { pending: "pending", done: "done", skipped: "skipped" },
       default: "pending", validate: true
  enum :kind, { care: "care", watering: "watering", maintenance: "maintenance", weather_alert: "weather_alert" },
       default: "care", validate: true
  enum :priority, { normal: "normal", important: "important" }, default: "normal", validate: true
  enum :time_of_day, { morning: "morning", afternoon: "afternoon", evening: "evening", anytime: "anytime" },
       validate: { allow_nil: true }

  validates :title, :due_on, presence: true
  validates :duration_min, numericality: { only_integer: true, greater_than: 0 }, allow_nil: true

  # The first task of a plan: buy everything (StartTasks). Today shows it first and opens it to the
  # plan's shopping list (TasksHelper#task_steps).
  def supplies?
    planting_id.nil? && title == SUPPLIES_TITLE
  end

  # A task about picking the crop ("Is your basil ready to pick?", "Harvest the chard"):
  # shown with the orange scissors instead of its kind's icon (TasksHelper#task_kind)
  def harvest?
    title.to_s.match?(/ready to pick|harvest/i)
  end

  # Still pending from the last week (sowing, planting out, checks...), newest first
  scope :missed, lambda { |today = Date.today|
    pending.where(due_on: (today - MISSED_DAYS)...today).where.not(kind: SAME_DAY_KINDS).order(due_on: :desc, id: :asc)
  }
end
