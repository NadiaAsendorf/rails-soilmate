# One-click plan for a space (the "Quick plan" button).
#
#   plan = PlanGenerator.new(space).call
#   plan.persisted? # => true, or false with plan.errors explaining why
#
# CropFinder decides which crops *can* grow (enough sun, sowing season).
# The AI (AiCropPicker) chooses which of those suit the gardener best and
# writes a summary. Without an AI answer, the simple rules choose instead.
# PlanBuilder then saves the plan, plantings, tasks and estimates.
class PlanGenerator
  MAX_CROPS = 3

  def initialize(space, today: Date.today)
    @space = space
    @today = today
  end

  def call
    candidates = CropFinder.new(@space, today: @today).call
    return plan_without_crops if candidates.empty?

    choice = choose_crops(candidates)
    PlanBuilder.new(@space, today: @today).call(
      title: self.class.default_title(@space, @today),
      summary: choice[:summary],
      plantings: PlanBuilder.even_split(@space, choice[:crops])
    )
  end

  # "Berlin Balcony – April 2027"
  def self.default_title(space, today)
    "#{space.name} – #{today.strftime('%B %Y')}"
  end

  private

  # An unsaved plan whose error explains why nothing could be planned
  def plan_without_crops
    plan = Plan.new(space: @space, title: self.class.default_title(@space, @today))
    plan.errors.add(:base, "No crops fit this space right now. Try again next month!")
    plan
  end

  # => { crops: [...], summary: "..." }
  def choose_crops(candidates)
    AiCropPicker.new(@space, candidates, today: @today).call || rule_based_choice(candidates)
  end

  def rule_based_choice(candidates)
    crops = candidates.first(MAX_CROPS)
    names = crops.map(&:name).sort.to_sentence
    { crops: crops, summary: "A starter plan with #{names}, picked for your sun and the season." }
  end
end
