# The maths behind the live garden's 3D drawing ("Your mini balcony", IsoBalcony and IsoBoxes): turns a point
# on the space, in metres, into a point in the SVG, with the usual isometric angles (30°).
# x runs along the length, y across the width and z up. The back corner (0, 0) is at the top of the drawing.
#
#   projection = IsoProjection.new(length_m: 2.5, width_m: 1.6)
#   projection.point(2.5, 0, 1)            # => [x, y] in drawing units
#   projection.points([0, 0], [2.5, 0])     # => "x,y x,y" for an SVG polygon or polyline
class IsoProjection
  SCALE = 100.0  # drawing units per metre
  COS30 = Math.cos(Math::PI / 6)
  SLAB_M = 0.12  # how thick the floor looks
  PAD = 14.0     # empty border around the drawing

  def initialize(length_m:, width_m:)
    @length = length_m
    @width = width_m
  end

  # Room above the back corner for the railing, the plants and their labels (more on a big space)
  def room_above_m
    [1.25, (@length + @width) * 0.28].max
  end

  def width
    ((@length + @width) * COS30 * SCALE) + (2 * PAD)
  end

  def height
    ((@length + @width) * 0.5 * SCALE) + ((SLAB_M + room_above_m) * SCALE) + (2 * PAD)
  end

  def point(along, across, up_m = 0)
    [((along - across) * COS30 * SCALE) + (@width * COS30 * SCALE) + PAD,
     ((along + across) * 0.5 * SCALE) - (up_m * SCALE) + (room_above_m * SCALE) + PAD].map { |value| value.round(1) }
  end

  def points(*corners)
    corners.map { |corner| point(*corner).join(",") }.join(" ")
  end

  # [x1, y1, x2, y2] for an SVG line
  def line(from, to)
    point(*from) + point(*to)
  end

  # How wide something spanning this many metres (length + width) looks, in % of the drawing
  def span_percent(metres)
    percent(metres * COS30 * SCALE, width)
  end

  def percent(value, total)
    (value * 100 / total).round(2)
  end
end
