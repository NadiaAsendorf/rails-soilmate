class Planting < ApplicationRecord
  belongs_to :plan
  belongs_to :crop
  has_many :tasks, dependent: :destroy
  has_many :harvests, dependent: :destroy
  has_many :chats, dependent: :nullify # keep the conversation if the crop is removed

  enum :stage, { seedling: "seedling", growing: "growing", fruiting: "fruiting",
                 harvesting: "harvesting", done: "done" },
       default: "seedling", validate: true

  # How it's doing, apart from how far it has grown: a plant with issues keeps its stage
  enum :health, { healthy: "healthy", struggling: "struggling", died: "died" },
       default: "healthy", validate: true

  validates :area_m2, numericality: { greater_than: 0 }, allow_nil: true

  # The lessons of the crop page's growing guide, in reading order (ScreensHelper#crop_lessons).
  # learned_lessons holds the ones the gardener ticked "Got it".
  LESSONS = %w[quantity sow watering problems ready companions kitchen keeping].freeze
  validate :lessons_are_known

  # A plant that died needs no more care
  after_save :skip_open_tasks, if: -> { saved_change_to_health? && died? }

  # "Got it" on a lesson of the growing guide (once, however often it's ticked)
  def learn!(lesson)
    update!(learned_lessons: (learned_lessons + [lesson.to_s]).uniq)
  end

  def learned?(lesson)
    learned_lessons.include?(lesson.to_s)
  end

  # What the crop page's dropdown shows: the stage while it's fine, else "struggling" or "died"
  def status
    healthy? ? stage : health
  end

  # The crop page's dropdown sets either the health ("struggling", "died") or a stage, which
  # also means the plant is fine again. Anything else is an unknown stage (the validation says so).
  def status=(value)
    if %w[struggling died].include?(value.to_s)
      self.health = value
    else
      self.stage = value
      self.health = "healthy"
    end
  end

  def display_name
    "#{crop.name} (#{plan.title})"
  end

  private

  def lessons_are_known
    unknown = learned_lessons - LESSONS
    errors.add(:learned_lessons, "has unknown lessons: #{unknown.join(', ')}") if unknown.any?
  end

  def skip_open_tasks
    tasks.pending.update_all(status: "skipped")
  end
end
