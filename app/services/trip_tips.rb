# The tips for getting plants ready for a trip, picked for TripPrep's verdict: the basics always,
# watering tricks when the plants need a little help, a plant sitter when they need a lot.
#
#   TripTips.new(verdict: :needs_help, days: 10, indoors: false, every: 2).call
#   # => [{ icon: :droplet, title: "Water deeply", text: "..." }, ...]
class TripTips
  # Tricks that keep pots moist for a few more days (when the plants need a little help)
  TRICKS = [
    { icon: :droplet, title: "Water bottle drip",
      text: "Fill a plastic bottle, poke 2–3 small holes in the cap and push it upside down into the soil. " \
            "It drips slowly for 2–4 days." },
    { icon: :wrench, title: "Wick watering",
      text: "Put a bucket of water a bit higher than the pots and run a cotton cord or a strip of old T-shirt " \
            "from the water into each pot's soil: the plants drink as they need." },
    { icon: :leaf, title: "Cover the soil",
      text: "A layer of straw, dry leaves or cardboard on the soil keeps it moist for longer." },
    { icon: :droplet, title: "Saucers with water",
      text: "Stand the pots in saucers with 1–2 cm of water. Not for more than a week: roots don't like " \
            "sitting in water." }
  ].freeze

  def initialize(verdict:, days:, indoors:, every:)
    @verdict = verdict
    @days = days
    @indoors = indoors
    @every = every
  end

  def call
    tips = basics
    tips += TRICKS unless @verdict == :fine
    tips += plant_sitter if @verdict == :needs_help
    tips
  end

  private

  def basics
    [
      tip(:droplet, "Water deeply",
          "The evening before you leave, water every pot until it runs out of the bottom."),
      (@indoors ? indoor_spot : shady_spot),
      tip(:scissors, "Pick what's ripe",
          "Harvest everything that's ready, or it will be over by the time you're back.")
    ]
  end

  def shady_spot
    tip(:sun, "Move pots into the shade",
        "Group them close together in a shady, sheltered corner: they dry out much slower than alone in the sun.")
  end

  def indoor_spot
    tip(:thermometer, "Away from the heater",
        "Move the pots away from the radiator and out of strong midday sun, close together so they keep " \
        "each other moist.")
  end

  def plant_sitter
    tips = [tip(:home, "Ask someone to water",
                "Give a neighbour or friend a key and show them the plants. Leave a note: which pots, how much " \
                "water and about every #{@every} #{'day'.pluralize(@every)}. A photo of how they should look helps.")]
    return tips if @days < TripPrep::LONG_TRIP_DAYS

    tips << tip(:clock, "Drip watering kit",
                "For a long trip, a drip watering set with a tap timer (garden centre, about €30) waters by " \
                "itself. Test it for a few days before you leave.")
  end

  def tip(icon, title, text)
    { icon: icon, title: title, text: text }
  end
end
