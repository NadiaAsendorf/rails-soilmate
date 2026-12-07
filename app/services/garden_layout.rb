# A simplified picture of a space for My Space: one rectangle for the whole space, split into a
# block per crop, sized by its share of the area, plus a "Free" block for what's left.
# It shows how much room each crop takes, not where it really grows.
#
#   GardenLayout.new(space, plan.plantings).call
#   # => { width: 100, height: 60,
#   #      blocks: [{ name: "Kale", area_m2: 2, category: "leafy", free: false, planting_id: 7, stage: "growing",
#   #                 x: 0, y: 0, w: 50, h: 60 }, ...] }
#
# Returns nil when there's nothing to draw (no crops with an area). Sizes are in drawing units,
# for an SVG with viewBox "0 0 width height" (components/garden_layout).
class GardenLayout
  WIDTH = 100
  HEIGHT = 60

  def initialize(space, plantings)
    @space = space
    @plantings = plantings.select { |planting| planting.area_m2.to_f.positive? }
  end

  def call
    return nil if @plantings.empty?

    { width: WIDTH, height: HEIGHT, blocks: split(items, { x: 0, y: 0, w: WIDTH, h: HEIGHT }) }
  end

  private

  # The crops, biggest first, then the free space (if the crops don't fill the space)
  def items
    crops = @plantings.sort_by { |planting| -planting.area_m2 }.map do |planting|
      { name: planting.crop.name, area_m2: planting.area_m2, category: planting.crop.category, free: false,
        planting_id: planting.id, stage: planting.stage }
    end
    free_m2 = @space.area_m2.to_f - crops.sum { |crop| crop[:area_m2].to_f }
    crops << { name: "Free", area_m2: free_m2.round(2), category: nil, free: true } if free_m2 >= 0.05
    crops
  end

  # Splits the rectangle ({ x:, y:, w:, h: }) in two parts of about the same area, along its longer side,
  # and repeats inside each part until every item has its own block (a simple "treemap").
  def split(list, rect)
    return [list.first.merge(rect)] if list.size == 1

    first, second = halves(list)
    share = area(first) / area(list)
    split(first, first_part(rect, share)) + split(second, second_part(rect, share))
  end

  # The first part: the left share of a wide rectangle, or the top share of a tall one
  def first_part(rect, share)
    return rect.merge(w: rect[:w] * share) if rect[:w] >= rect[:h]

    rect.merge(h: rect[:h] * share)
  end

  # The second part: what's left on the right, or below
  def second_part(rect, share)
    if rect[:w] >= rect[:h]
      rect.merge(x: rect[:x] + (rect[:w] * share), w: rect[:w] * (1 - share))
    else
      rect.merge(y: rect[:y] + (rect[:h] * share), h: rect[:h] * (1 - share))
    end
  end

  # Cuts the list where the running total gets closest to half of the area
  def halves(list)
    half = area(list) / 2
    running = 0
    cut = list.index do |item|
      running += item[:area_m2].to_f
      running >= half
    end
    cut = cut.clamp(0, list.size - 2)
    [list[0..cut], list[(cut + 1)..]]
  end

  def area(list)
    list.sum { |item| item[:area_m2].to_f }
  end
end
