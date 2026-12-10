# The 3D view of the live garden card ("Your mini balcony"): the space drawn in isometric 3D at its real
# length × width, with one planter box per crop (IsoBoxes), a railing with little lights along the two back
# edges and tiles on the floor. The maths of the 3D is IsoProjection.
#
#   IsoBalcony.new(length_m: 2.5, width_m: 1.6, areas: [0.5, 1, 0.3, 0.8, 0.4]).call
#   # => { width: 455.0, height: 410.0,                       # the SVG's viewBox ("0 0 width height")
#   #      floor: { top: "x,y x,y ...", front_left: "...", front_right: "..." },
#   #      tiles: [[x1, y1, x2, y2], ...], rails: { posts: [[x1, y1, x2, y2], ...], top: "x,y ..." },
#   #      lights: [[x, y], ...],
#   #      boxes: [{ top:, soil:, left_side:, right_side:, x:, y:, w:, plants:, layer: }, ...] }  # see IsoBoxes
class IsoBalcony
  RAIL_M = 1.0 # railing height

  def initialize(length_m:, width_m:, areas:)
    @length = length_m.to_f
    @width = width_m.to_f
    @areas = areas
    @projection = IsoProjection.new(length_m: @length, width_m: @width)
  end

  def call
    { width: @projection.width.round(1), height: @projection.height.round(1), floor: floor, tiles: tiles,
      rails: rails, lights: lights,
      boxes: IsoBoxes.new(@projection, length_m: @length, width_m: @width, areas: @areas).call }
  end

  private

  def floor
    length = @length
    width = @width
    slab = -IsoProjection::SLAB_M
    { top: @projection.points([0, 0], [length, 0], [length, width], [0, width]),
      front_left: @projection.points([0, width], [length, width], [length, width, slab], [0, width, slab]),
      front_right: @projection.points([length, 0], [length, width], [length, width, slab], [length, 0, slab]) }
  end

  def tile_step
    longest = [@length, @width].max
    if longest <= 6 then 0.5
    elsif longest <= 20 then 1.0
    else 2.0
    end
  end

  # Tile joints inside the floor, both ways
  def tiles
    steps_inside(@length).map { |along| @projection.line([along, 0], [along, @width]) } +
      steps_inside(@width).map { |across| @projection.line([0, across], [@length, across]) }
  end

  def steps_inside(side)
    (1..((side / tile_step).ceil)).map { |index| index * tile_step }.select { |at| at < side - 0.01 }
  end

  def back_edges
    [[0, @width], [0, 0], [@length, 0]]
  end

  # Posts about every metre along the two back edges, joined by a top rail
  def rails
    posts = edge_points(back_edges, 1.0).map do |along, across|
      @projection.line([along, across, 0], [along, across, RAIL_M])
    end
    { posts: posts, top: @projection.points(*back_edges.map { |along, across| [along, across, RAIL_M] }) }
  end

  # Little lights hanging from the top rail, dipping between the posts
  def lights
    edge_points(back_edges, 0.3).each_with_index.map do |(along, across), index|
      sag = 0.05 + (0.06 * Math.sin(Math::PI * (index % 4) / 4.0))
      @projection.point(along, across, RAIL_M - sag)
    end
  end

  # Evenly spaced points (about every `spacing` metres) along a path through the corners
  def edge_points(corners, spacing)
    corners.each_cons(2).flat_map do |(x1, y1), (x2, y2)|
      length = Math.hypot(x2 - x1, y2 - y1)
      count = [(length / spacing).round, 1].max
      (0...count).map { |index| [x1 + ((x2 - x1) * index / count), y1 + ((y2 - y1) * index / count)] }
    end + [corners.last]
  end
end
