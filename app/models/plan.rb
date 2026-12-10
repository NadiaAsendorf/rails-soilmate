class Plan < ApplicationRecord
  belongs_to :space
  has_one :user, through: :space
  has_many :plantings, dependent: :destroy
  has_many :tasks, dependent: :destroy
  has_many :chats, dependent: :nullify # keep the planning conversation if the plan is deleted
  has_many :harvests, through: :plantings

  enum :status, { active: "active", archived: "archived" }, default: "active", validate: true

  validates :title, presence: true
  # Today, My Space and the chat show "the" active plan of a space, so there is only one.
  # New plans archive the previous one (PlanBuilder); the database enforces it too.
  validate :only_active_plan_in_space, if: :active?

  # How long Today waits for a new plan's weeks of care (CareTaskPlanJob takes ~20 s; the AI gives up at 20 s
  # and the rules fill in). After that something went wrong or there was nothing to plan: stop waiting.
  CARE_PLANNING_TIME = 3.minutes

  # A brand-new plan whose weeks of care are still being planned in the background: only the first day's
  # tasks so far. Weather alerts don't count, they aren't care.
  def care_pending?(today: Date.today, now: Time.current)
    return false unless active? && created_at > now - CARE_PLANNING_TIME

    !tasks.where("due_on > ?", today).where.not(kind: "weather_alert").exists?
  end

  # The crops still in the ground: done and died ones are history
  def growing_plantings
    plantings.includes(:crop).reject { |planting| planting.done? || planting.died? }
  end

  private

  def only_active_plan_in_space
    other = Plan.active.where(space_id: space_id).where.not(id: id).first
    return if other.nil?

    errors.add(:status, "can't be active: this space already has an active plan (#{other.title})")
  end
end
