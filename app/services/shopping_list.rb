# What to buy before starting a plan: seeds or young plants for each crop (from PlantingQuantity),
# then the supplies: trays, pots or boxes, compost, canes and a watering can. Rough amounts for
# beginners, worked out from the areas and the space's growing method and soil depth.
#
#   ShoppingList.new(space, [{ crop: basil, area_m2: 0.2 }]).call  # e.g. for a proposal
#   ShoppingList.for_plan(plan).call                                 # for an approved plan
#   ShoppingList.for_proposal(space, message.proposal).call         # for a planning chat proposal
#   # => { plants: [{ name: "Basil", amount: "1 packet of seeds", note: "you'll sow about 10 seeds" }],
#   #      supplies: [{ name: "Potting compost", amount: "1 bag of 40 L", note: "..." }, ...] }
class ShoppingList
  BAG_LITRES = 40
  BIG_POT_SPACING_CM = 40 # plants this far apart get their own big pot (tomatoes, courgettes)
  BOX_M2 = 0.16           # a railing box of about 80 × 20 cm
  BIG_POT_LITRES = 20
  TRAY_COMPOST_LITRES = 4 # a 30 × 40 cm tray filled 3 cm deep
  BED_METHODS = %w[raised_bed in_ground].freeze
  # Crops that need something to climb or lean on
  SUPPORTED = ["Cherry Tomato", "Climbing Beans", "Sugar Snap Peas", "Snack Cucumber", "Aubergine",
               "Sweet Pepper", "Broad Beans", "Raspberries"].freeze

  # What you buy for each way of starting: [what is counted, the word, where to get it]
  BUY = {
    "young_plants" => [:plants, "young plant", "from a garden centre"],
    "cloves" => [:packets, "bulb", "garden-centre garlic, not supermarket"],
    "seed_potatoes" => [:plants, "seed potato", "from a garden centre"],
    "grow_kit" => [:plants, "grow kit", "online or at a garden centre"]
  }.freeze

  def self.for_plan(plan)
    items = plan.plantings.includes(:crop).map { |planting| { crop: planting.crop, area_m2: planting.area_m2 } }
    new(plan.space, items)
  end

  # For a proposal in a planning chat ({ "crops" => [{ "crop_id", "area_m2" }] }). Areas are capped
  # like on approval (Crop#fit_area: tray crops get two trays at most).
  def self.for_proposal(space, proposal)
    crops = Crop.where(id: proposal["crops"].map { |crop| crop["crop_id"] }).index_by(&:id)
    items = proposal["crops"].filter_map do |item|
      crop = crops[item["crop_id"]]
      crop && { crop: crop, area_m2: crop.fit_area(item["area_m2"].to_f) }
    end
    new(space, items)
  end

  def initialize(space, items)
    @space = space
    @items = items.map { |item| item.merge(quantity: PlantingQuantity.new(Planting.new(item)).call) }
  end

  def call
    { plants: @items.map { |item| plant_line(item) }, supplies: supplies }
  end

  private

  # --- Seeds and plants ---

  def plant_line(item)
    quantity = item[:quantity] || {}
    counted, word, note = BUY[item[:crop].start_with]
    return { name: item[:crop].name, amount: count(quantity[counted] || 1, word), note: note } if word

    { name: item[:crop].name, amount: "#{count(quantity[:packets] || 1, 'packet')} of seeds",
      note: seeds_note(quantity) }
  end

  def seeds_note(quantity)
    quantity[:seeds] ? "you'll sow about #{quantity[:seeds].to_fs(:delimited)} seeds" : nil
  end

  # --- Supplies ---

  def supplies
    [*tray_lines, *soil_lines, support_line, watering_line].compact
  end

  def tray_items = @items.select { |item| tray?(item) }
  def soil_items = @items.reject { |item| tray?(item) || item[:crop].start_with_grow_kit? }
  def tray?(item) = item[:crop].spacing_cm.to_i.between?(1, PlantingQuantity::THICK_SOWING_CM)

  def tray_lines
    trays = tray_items.sum { |item| [(item[:area_m2].to_f / PlantingQuantity::TRAY_M2).round, 1].max }
    return [] if trays.zero?

    [{ name: "Seed trays", amount: trays.to_s, note: "about 30 × 40 cm, with a tray underneath to water from below" },
     { name: "Seed compost", amount: "#{trays * TRAY_COMPOST_LITRES} L", note: "fine compost, 3 cm deep per tray" }]
  end

  def soil_lines
    return [] if soil_items.empty?

    # Only beds: top them up. With pots too, we can't tell which crop goes where, so list the containers.
    methods = @space.growing_methods
    return [bed_line] if methods.any? && (methods - BED_METHODS).empty?

    [big_pots_line, boxes_line, compost_line].compact
  end

  # A bed already has soil: a bag per m² of fresh compost to mix into the top
  def bed_line
    bags = soil_items.sum { |item| item[:area_m2].to_f }.ceil
    { name: "Compost to top up the bed", amount: bags_text(bags), note: "mix it into the top of the soil" }
  end

  def big_plants = soil_items.select { |item| item[:crop].spacing_cm.to_i >= BIG_POT_SPACING_CM }
  def small_plants = soil_items - big_plants

  def big_pot_count = big_plants.sum { |item| item.dig(:quantity, :plants) || 1 }

  def big_pots_line
    return nil if big_pot_count.zero?

    { name: "Big pots (about #{BIG_POT_LITRES} L)", amount: big_pot_count.to_s,
      note: "one per plant: #{big_plants.map { |item| item[:crop].name }.join(', ')}" }
  end

  def boxes_line
    area = small_plants.sum { |item| item[:area_m2].to_f }
    return nil if area.zero?

    boxes = (area / BOX_M2).ceil
    { name: "Boxes or pots for the rest", amount: "#{count(boxes, 'box')} (80 × 20 cm)",
      note: "with holes in the bottom so water can drain" }
  end

  # Litres = m² × cm of soil × 10, plus the big pots
  def compost_line
    depth_cm = @space.soil_depth_cm || 30
    litres = (small_plants.sum { |item| item[:area_m2].to_f } * depth_cm * 10) + (big_pot_count * BIG_POT_LITRES)
    { name: "Potting compost", amount: bags_text((litres / BAG_LITRES).ceil),
      note: "about #{litres.round} L, peat-free if you can" }
  end

  def support_line
    names = @items.map { |item| item[:crop].name } & SUPPORTED
    return nil if names.empty?

    { name: "Canes or netting", amount: "1 per plant", note: "to hold up #{names.join(', ')}" }
  end

  def watering_line = { name: "Watering can", amount: "1", note: "with a fine rose, so seeds don't wash away" }

  def bags_text(bags)
    "#{count([bags, 1].max, 'bag')} of #{BAG_LITRES} L"
  end

  def count(number, word)
    "#{number} #{word.pluralize(number)}"
  end
end
