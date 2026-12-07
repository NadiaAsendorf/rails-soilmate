# How a planting is doing (Planting#health) next to its growth stage (ScreensHelper::STAGE_PILLS).
module PlantingsHelper
  # How it's doing, when not fine: shown instead of the stage on crop tiles and cards
  HEALTH_PILLS = {
    "struggling" => ["Has issues", :warn],
    "died" => ["Died", :solid]
  }.freeze

  # [text, variant] for a planting's badge: its health when it isn't fine, else its stage
  def planting_badge(planting)
    HEALTH_PILLS.fetch(planting.health) { [stage_label(planting.stage), stage_variant(planting.stage)] }
  end

  # The crop page's dropdown (Planting#status=): the stages, then how it's doing
  def planting_status_options
    { "Growth" => ScreensHelper::STAGE_PILLS.map { |stage, (label, _variant)| [label, stage] },
      "How it's doing" => HEALTH_PILLS.map { |health, (label, _variant)| [label, health] } }
  end
end
