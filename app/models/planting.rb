class Planting < ApplicationRecord
  belongs_to :plan
  belongs_to :crop
  has_many :tasks, dependent: :destroy
  has_many :harvests, dependent: :destroy
  has_many :chats, dependent: :nullify # keep the conversation if the crop is removed

  enum :stage, { seedling: "seedling", growing: "growing", fruiting: "fruiting",
                 harvesting: "harvesting", done: "done" },
       default: "seedling", validate: true

  # The stage follows the days like the growth bar (growth_stage), until the gardener picks one
  # (stage_chosen). Seedling for the first few days, fruiting from 60% for fruit crops, harvest-ready at 100%.
  SEEDLING_UNTIL_PERCENT = 5
  FRUITING_FROM_PERCENT = 60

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

  # How far it is from planting day to the expected first harvest (0-100), like the growth bar
  def growth_percent(today = Date.today)
    return 0 if planted_on.nil? || expected_harvest_on.nil? || today < planted_on # not sown yet
    return 100 if expected_harvest_on <= planted_on

    ((today - planted_on).to_f * 100 / (expected_harvest_on - planted_on)).round.clamp(0, 100)
  end

  # The stage to show: the one picked by hand (or "done"), else the one the days give
  def growth_stage(today = Date.today)
    return stage if stage_chosen? || done?

    stage_at(growth_percent(today))
  end

  # What the crop page's dropdown shows: the stage while it's fine, else "struggling" or "died"
  def status
    healthy? ? growth_stage : health
  end

  # The crop page's dropdown sets the health ("struggling", "died"), "auto" (follow the days again) or a
  # stage picked by hand; both of those also mean the plant is fine again. Anything else is an unknown stage.
  def status=(value)
    if %w[struggling died].include?(value.to_s)
      self.health = value
    elsif value.to_s == "auto"
      self.stage_chosen = false
      self.health = "healthy"
    else
      self.stage = value
      self.stage_chosen = true
      self.health = "healthy"
    end
  end

  def display_name
    "#{crop.name} (#{plan.title})"
  end

  private

  def stage_at(percent)
    if percent >= 100 then "harvesting"
    elsif percent >= FRUITING_FROM_PERCENT && crop&.category == "fruit" then "fruiting"
    elsif percent >= SEEDLING_UNTIL_PERCENT then "growing"
    else "seedling"
    end
  end

  def lessons_are_known
    unknown = learned_lessons - LESSONS
    errors.add(:learned_lessons, "has unknown lessons: #{unknown.join(', ')}") if unknown.any?
  end

  def skip_open_tasks
    tasks.pending.update_all(status: "skipped")
  end
end
