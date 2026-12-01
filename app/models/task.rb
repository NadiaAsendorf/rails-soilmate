class Task < ApplicationRecord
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
end
