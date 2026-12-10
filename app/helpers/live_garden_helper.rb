# The live garden card on My Space (spaces/_live_garden): its title, the line under it, its pill, the sky and
# the falling rain. No measurements are shown (the drawing is to scale). How each crop is drawn is
# GardenPlantsHelper; the numbers come from LiveGarden.
module LiveGardenHelper
  # Raindrops (or snowflakes) for the sky: [left %, delay in s], spread out but always the same
  SKY_DROPS = Array.new(40) { |index| [((index * 37) + 7) % 100, ((index * 0.29) % 1.2).round(2)] }.freeze

  # The "What do the signs mean?" popover (phones can't hover, so the signs need words somewhere)
  LEGEND = [
    { icon: :alert, variant: :warn, title: "Red !",
      text: "This crop has a missed task: something from the last few days is still to do. Tap the ! to open it." },
    { icon: :basket, variant: :pop, title: "Pick me!",
      text: "Harvest-ready. After you log a harvest it rests for a week (\"Just picked\") before it asks again." },
    { icon: :trending, title: "Growth bar",
      text: "The upright bar next to each plant fills up as it grows. Full and coral means harvest-ready." },
    { icon: :sprout, title: "Stages",
      text: "Seedling (a tiny sprout), Growing, Fruiting (tomatoes, berries…), then Harvest-ready. They move on by " \
            "themselves with the days; you can pick one on the crop's page." },
    { icon: :leaf, title: "Tap a plant",
      text: "See what it needs (sun, water, how far it has grown) and open its page." },
    { icon: :sun, title: "Low sun",
      text: "Some crops want more sun than this space gets: they grow, but slower." },
    { icon: :cloud_sun, title: "The sky",
      text: "Shows the weather in your city right now: sun, clouds, rain, snow, and stars at night." }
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
