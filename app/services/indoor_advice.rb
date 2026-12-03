# Should this planting grow indoors for now? Tray crops (cress, microgreens, pea shoots, mushroom
# kits: the crops without a planting window) need warmth, so on a balcony, terrace or garden in the
# cold months they belong on a bright windowsill. Nil when no advice is needed (windowsill spaces
# are indoors already, other crops follow their planting window).
#
#   IndoorAdvice.new(planting).call
#   # => { short: "Indoors for now", text: "Grow it indoors on a bright windowsill for now: ..." }
class IndoorAdvice
  def initialize(planting, today: Date.today)
    @crop = planting.crop
    @space = planting.plan.space
    @today = today
  end

  def call
    return nil if @space.indoors? || @crop.sow_from_month.present?
    return nil unless GrowingSeason.new(latitude: @space.latitude, date: @today).cold?

    { short: "Indoors for now", text: text }
  end

  private

  def text
    warmth = @crop.min_temp_c ? " (it needs at least #{@crop.min_temp_c} °C)" : ""
    "Grow it indoors on a bright windowsill for now: outside it's too cold until spring#{warmth}. " \
      "A kitchen or living-room window is perfect; keep it away from radiators."
  end
end
