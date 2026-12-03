# How much to plant for one planting: how many plants fit its area, how far apart,
# and how many seeds, packets, cloves or young plants that means.
#
#   PlantingQuantity.new(planting).call
#   # => { plants: 9, spacing_cm: 20, seeds: 18, packets: 1,
#   #      text: "About 9 plants, 20 cm apart. Sow 2 seeds per spot and keep the strongest: ..." }
#
# Plants = area ÷ (spacing × spacing), the usual square spacing for pots and beds,
# rounded to the nearest whole plant.
# Returns nil when the area or the crop's spacing is unknown.
class PlantingQuantity
  THICK_SOWING_CM = 2     # microgreens and cress: sown thickly, not one by one
  THIN_SOWING_CM = 10     # below this, sow one seed per spot (radishes, carrots)
  SEEDS_PER_SPOT = 2      # bigger crops: sow 2 and keep the strongest
  TRAY_M2 = 0.12          # a standard seed tray, about 30 × 40 cm

  def initialize(planting)
    @planting = planting
    @crop = planting.crop
  end

  def call
    return nil if @crop.spacing_cm.nil? || @planting.area_m2.to_f.zero?

    { plants: plants, spacing_cm: spacing, seeds: seeds, packets: packets, text: text }
  end

  private

  def spacing = @crop.spacing_cm

  def plants
    @plants ||= [(@planting.area_m2.to_f * 10_000 / (spacing * spacing)).round, 1].max
  end

  # Seeds to sow (nil for young plants and seed potatoes, which are counted as plants)
  def seeds
    return nil unless @crop.start_with_seeds? || @crop.start_with_cloves?
    return plants if @crop.start_with_cloves? || spacing < THIN_SOWING_CM

    plants * SEEDS_PER_SPOT
  end

  # Packets of seeds, or bulbs of garlic
  def packets
    return nil if seeds.nil? || @crop.seeds_per_packet.nil?

    (seeds.to_f / @crop.seeds_per_packet).ceil
  end

  def text
    case @crop.start_with
    when "young_plants" then "Buy #{plants} young #{'plant'.pluralize(plants)} and plant them #{spacing} cm apart."
    when "grow_kit" then "Buy #{plants} grow #{'kit'.pluralize(plants)} and keep them somewhere shady and humid."
    when "seed_potatoes" then "Plant #{plants} seed #{plants == 1 ? 'potato' : 'potatoes'}, #{spacing} cm apart."
    when "cloves" then "Plant #{plants} cloves, pointy end up, #{spacing} cm apart: about #{bulbs_text}."
    else seeds_text
    end
  end

  def seeds_text
    if spacing <= THICK_SOWING_CM
      trays = [(@planting.area_m2.to_f / TRAY_M2).round, 1].max
      "Sow thickly in #{trays} seed #{'tray'.pluralize(trays)} (about 30 × 40 cm each): " \
        "about #{seeds.to_fs(:delimited)} seeds, #{packets_text}."
    elsif spacing < THIN_SOWING_CM
      "About #{plants} plants. Sow 1 seed every #{spacing} cm: #{seeds} seeds, #{packets_text}."
    else
      "About #{plants} #{'plant'.pluralize(plants)}, #{spacing} cm apart. " \
        "Sow #{SEEDS_PER_SPOT} seeds per spot and keep the strongest: #{seeds} seeds, #{packets_text}."
    end
  end

  def packets_text
    return "a packet is usually plenty" if packets.nil?

    packets == 1 ? "so 1 packet is plenty" : "so #{packets} packets"
  end

  def bulbs_text
    packets ? "#{packets} #{'bulb'.pluralize(packets)}" : "one bulb per 10 cloves"
  end
end
