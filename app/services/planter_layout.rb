# The side view of the live garden card ("Inside your planter"): the space drawn as one long planter, to scale,
# with a part of it for each crop. No measurements are shown: the size is only seen in the drawing.
#
#   PlanterLayout.new(length_m: 2.5, width_m: 1.6, areas: [0.8, 1.6]).call
#   # => { width: 83.33,                                                     # in % of the scene's width
#   #      slots: [{ left: 0.0, width: 20.0 }, { left: 20.0, width: 40.0 }],  # in % of the planter's length
#   #      free: { left: 60.0, width: 40.0 } }                               # the empty soil, or nil
#
# The planter is as wide as its real length: FULL_WIDTH_M or more fills the scene, shorter ones are narrower
# (and centred). A crop takes as much of the planter's length as its area needs (area ÷ width).
class PlanterLayout
  # A planter this long (or longer) fills the whole width of the drawing
  FULL_WIDTH_M = 3.0
  # A tiny planter (a short windowsill) is still drawn at least this wide, or its plants wouldn't fit
  MIN_WIDTH_PERCENT = 20.0
  # A crop never gets less than this share of the planter, or its drawing and name would be too thin on a phone
  # (16% made "G…" slivers). The planter holds up to 4 crops (LiveGarden::PLANTER_MAX_CROPS), so they still fit;
  # with more (phones), `widths` shares the planter out.
  MIN_SLOT_PERCENT = 25.0

  def initialize(length_m:, width_m:, areas:)
    @length = length_m.to_f
    @width = width_m.to_f
    @areas = areas
  end

  def call
    { width: width, slots: slots, free: free }
  end

  private

  def width
    (@length / FULL_WIDTH_M * 100).clamp(MIN_WIDTH_PERCENT, 100.0).round(2)
  end

  def slots
    left = 0.0
    widths.map do |width|
      slot = { left: left.round(2), width: width }
      left += width
      slot
    end
  end

  # Each crop's share of the planter (%). When they need more than the planter has, they share it out.
  def widths
    @widths ||= begin
      shares = @areas.map { |area| [area.to_f / @width / @length * 100, MIN_SLOT_PERCENT].max }
      total = shares.sum
      shares = shares.map { |share| share * 100 / total } if total > 100
      shares.map { |share| share.round(2) }
    end
  end

  # What's left after the crops (nil when they fill the planter)
  def free
    used = widths.sum
    return nil if 100 - used < 1

    { left: used.round(2), width: (100 - used).round(2) }
  end
end
