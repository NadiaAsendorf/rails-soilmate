# The planter boxes of the live garden's 3D drawing (IsoBalcony): one box per crop, in a grid of cells over the
# floor (more columns along the longer side), each box in the middle of its cell. Bigger crops get bigger boxes.
#
#   IsoBoxes.new(projection, length_m: 2.5, width_m: 1.6, areas: [0.5, 1, 0.3]).call
#   # => [{ top:, soil:, left_side:, right_side:,   # SVG polygon points
#   #       x:, y:, w:,                             # where its plants stand, in % of the drawing
#   #       label_y:,                               # where its name goes: on the box's front corner, in %
#   #       plants:, layer: }, ...]                 # how many plants to draw; layer 0 = furthest back
class IsoBoxes
  BOX_FILL = 0.72         # a box takes this much of its grid cell
  PLANT_AREA_M2 = 0.25    # about one drawn plant per this much area (1 to 3 per box)

  def initialize(projection, length_m:, width_m:, areas:)
    @projection = projection
    @length = length_m
    @width = width_m
    @areas = areas.map { |area| area.to_f.positive? ? area.to_f : PLANT_AREA_M2 }
  end

  # layer says which boxes are drawn first: the ones furthest back
  def call
    placed = @areas.each_with_index.map { |area, index| box(cell_center(index), box_size(area), area) }
    layers = placed.each_index.sort_by { |index| placed[index][:depth] }
    placed.each_with_index.map { |item, index| item.except(:depth).merge(layer: layers.index(index)) }
  end

  private

  def columns
    Math.sqrt(@areas.size * @length / @width).ceil.clamp(1, @areas.size)
  end

  # [length, width] of one grid cell
  def cell
    [@length / columns, @width / (@areas.size.to_f / columns).ceil]
  end

  def cell_center(index)
    [((index % columns) + 0.5) * cell.first, ((index / columns) + 0.5) * cell.last]
  end

  # [length, width] of a box: the smallest is still 60% of the biggest
  def box_size(area)
    fill = Math.sqrt(area / @areas.max).clamp(0.6, 1.0) * BOX_FILL
    cell.map { |side| side * fill }
  end

  def box_height
    ([@length, @width].min * 0.18).clamp(0.22, 0.45)
  end

  def box(center, size, area)
    plant_x, plant_y = @projection.point(*center, box_height - 0.02)
    faces(center, size).merge(
      x: @projection.percent(plant_x, @projection.width), y: @projection.percent(plant_y, @projection.height),
      label_y: front_label_percent(center, size),
      w: @projection.span_percent(size.sum), plants: (area / PLANT_AREA_M2).round.clamp(1, 3), depth: center.sum
    )
  end

  # Halfway up the box's corner nearest to us: the name sits on the box itself. Under the box it
  # hung over the box in front of it.
  def front_label_percent(center, size)
    corner = center.zip(size).map { |middle, side| middle + (side / 2) }
    @projection.percent(@projection.point(*corner, box_height / 2).last, @projection.height)
  end

  # The faces we see: the top rim, the soil inside it and the two front sides
  def faces(center, size)
    x0, y0 = center.zip(size).map { |middle, side| middle - (side / 2) }
    x1, y1 = center.zip(size).map { |middle, side| middle + (side / 2) }
    top = box_height
    rim = size.min * 0.12
    { top: @projection.points([x0, y0, top], [x1, y0, top], [x1, y1, top], [x0, y1, top]),
      soil: @projection.points([x0 + rim, y0 + rim, top - 0.02], [x1 - rim, y0 + rim, top - 0.02],
                               [x1 - rim, y1 - rim, top - 0.02], [x0 + rim, y1 - rim, top - 0.02]),
      left_side: @projection.points([x0, y1, top], [x1, y1, top], [x1, y1, 0], [x0, y1, 0]),
      right_side: @projection.points([x1, y0, top], [x1, y1, top], [x1, y1, 0], [x1, y0, 0]) }
  end
end
