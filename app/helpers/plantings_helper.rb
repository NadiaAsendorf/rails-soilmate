# How a planting is doing (Planting#health) next to its growth stage (ScreensHelper::STAGE_PILLS).
module PlantingsHelper
  # How it's doing, when not fine: shown instead of the stage on crop tiles and cards
  HEALTH_PILLS = {
    "struggling" => ["Has issues", :warn],
    "died" => ["Died", :solid]
  }.freeze

  # [text, variant] for a planting's badge: its health when it isn't fine, else its stage
  def planting_badge(planting)
    HEALTH_PILLS.fetch(planting.health) { [stage_label(planting.growth_stage), stage_variant(planting.growth_stage)] }
  end

  # The crop page's dropdown (Planting#status=): the stages, then how it's doing
  # "Follow the days" lets the stage move on by itself again (Planting#growth_stage) after one was picked
  def planting_status_options
    stages = ScreensHelper::STAGE_PILLS.map { |stage, (label, _variant)| [label, stage] }
    { "Growth" => [["Follow the days (automatic)", "auto"]] + stages,
      "How it's doing" => HEALTH_PILLS.map { |health, (label, _variant)| [label, health] } }
  end

  # The dropdown's choice: "auto" while the stage follows the days and the plant is fine
  def planting_status_value(planting)
    planting.healthy? && !planting.stage_chosen? ? "auto" : planting.status
  end

  # An icon for each lesson of the growing guide (Planting::LESSONS)
  LESSON_ICONS = { "quantity" => :ruler, "sow" => :sprout, "watering" => :droplet, "problems" => :alert,
                   "ready" => :scissors, "companions" => :heart, "kitchen" => :bowl, "keeping" => :snowflake }.freeze

  # The growing guide as a learning path, plain values for components/learning_path:
  # each lesson with its icon, whether it's learned, whether it's the highlighted one (current) and its
  # "Got it" link; how many are learned; and the badge ("Swiss chard expert") once all are.
  def learning_path_locals(planting, lessons, just_earned: false)
    learned = planting.learned_lessons
    items = lessons.call.map do |lesson|
      lesson.merge(icon: LESSON_ICONS.fetch(lesson[:key]), done: learned.include?(lesson[:key]),
                   path: planting_lesson_path(planting, lesson[:key]))
    end
    current = next_lesson(items, learned.last)
    items.each { |item| item[:current] = item.equal?(current) }
    done = items.count { |item| item[:done] }

    { lessons: items, done: done, total: items.size, percent: items.empty? ? 0 : done * 100 / items.size,
      badge: ("#{planting.crop.name.capitalize} expert" if lessons.complete?(learned)), just_earned: just_earned }
  end

  private

  # The lesson to highlight: the first one still to learn after the lesson just learned (the last
  # in learned_lessons, which keeps the order of the clicks), or else the first one still to learn.
  # So the highlight follows the gardener, even when they jump ahead.
  def next_lesson(items, last_learned)
    after = items.index { |item| item[:key] == last_learned }
    later = after ? items[(after + 1)..] : []
    later.find { |item| !item[:done] } || items.find { |item| !item[:done] }
  end
end
