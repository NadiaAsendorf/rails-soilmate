# The live garden card on My Space (spaces/_live_garden): its title, the line under it, its pill, the sky and
# the falling rain. No measurements are shown (the drawing is to scale). How each crop is drawn is
# GardenPlantsHelper; the numbers come from LiveGarden.
module LiveGardenHelper
  # Raindrops (or snowflakes) for the sky: [left %, delay in s], spread out but always the same
  SKY_DROPS = Array.new(40) { |index| [((index * 37) + 7) % 100, ((index * 0.29) % 1.2).round(2)] }.freeze

  # The "What do the signs mean?" popover (phones can't hover, so the signs need words somewhere).
  # Each row shows the sign itself (spaces/_live_garden_legend draws it from :sign) and one short line.
  LEGEND = [
    { sign: :missed, text: "A task is waiting. Tap the ! to do it." },
    { sign: :pick, text: "Ready to pick. After a harvest it rests a week." },
    { sign: :growth, text: "Fills up as it grows. Orange means ready." },
    { sign: :stages, text: "Sprout, growing, ready: it moves on by itself." },
    { sign: :tap, text: "Tap a plant to see what it needs." },
    { sign: :low_sun, text: "Wants more sun than it gets: grows slower." },
    { sign: :sky, text: "The weather in your city, right now." }
  ].freeze

  def live_garden_legend_items
    LEGEND
  end

  # "37 days to go", "Harvest-ready"
  def garden_days_text(ready:, days_left:, picked: false)
    return "Just picked" if picked
    return "Harvest-ready" if ready
    return "Growing" if days_left.nil?

    "#{pluralize(days_left, 'day')} to go"
  end

  # How many drops fall from each sky: a few light ones in drizzle, many in a storm
  DROPS_PER_SKY = { drizzle: 10, rain: 26, storm: 40, snow: 24 }.freeze

  # The raindrops (or snowflakes) for this sky: [left %, delay in s]
  def garden_drops(sky)
    SKY_DROPS.first(DROPS_PER_SKY.fetch(sky, 0))
  end

  # The card's title and the line under it, the pill beside them ("2 ready") and, for the 3D balcony,
  # the planter's title for phones (they always get the planter: phone: { title:, subtitle: } or nil)
  def live_garden_head(garden, space)
    pill = ("#{garden[:ready_count]} ready" if garden[:ready_count].to_i.positive?)
    if garden[:view] == :balcony
      balcony_head(space).merge(pill: pill, phone: planter_head(garden))
    else
      planter_head(garden).merge(pill: pill, phone: nil)
    end
  end

  # "balcony", "terrace", "windowsill": the first word of the space's kind
  def live_garden_kind(space)
    space_choice_label(:kind, space.kind).to_s.split(%r{[ (/]}).first.to_s.downcase
  end

  # The card's sky classes: the weather and day or night (spaces/_live_garden_sky draws them)
  def live_garden_sky_classes(garden)
    ["sm-live-garden--#{garden[:sky]}", ("sm-live-garden--night" if garden[:night])].compact.join(" ")
  end

  private

  def balcony_head(space)
    { title: "Your mini #{live_garden_kind(space)}",
      subtitle: "A little 3D copy of your space, updated as your plants grow" }
  end

  def planter_head(garden)
    subtitle = if garden[:view] == :empty
                 "Nothing growing yet: your planter is waiting for its first crop"
               else
                 "See above and below the soil: leaves, roots and how close each crop is to harvest"
               end
    { title: "Inside your planter", subtitle: subtitle }
  end
end
