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

  # A plant that died needs no more care
  after_save :skip_open_tasks, if: -> { saved_change_to_health? && died? }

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

  def skip_open_tasks
    tasks.pending.update_all(status: "skipped")
  end
end
