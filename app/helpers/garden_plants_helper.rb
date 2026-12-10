# How each crop is drawn in the live garden card on My Space (spaces/_live_garden_plant): its plant family's
# drawing, its fruit colour, what it needs (for its popover) and its sway timing. The card itself is LiveGardenHelper.
#
#   garden_family("Cherry Tomato") # => { key: :tomato, svg: "tomato", height: :tall, fruit: :red, feeding: "..." }
module GardenPlantsHelper
  # Plant families: one drawing each (app/assets/images/garden/<svg>.svg), how tall it's drawn and how often it
  # likes feeding (the crops have no feeding column, so this is general advice per family)
  FAMILIES = {
    tomato: { svg: "tomato", height: :tall, feeding: "Every week once the flowers appear (tomato feed)" },
    aubergine: { svg: "aubergine", height: :medium, feeding: "Every week once the flowers appear (tomato feed)" },
    pepper: { svg: "pepper", height: :medium, feeding: "Every week once the flowers appear (tomato feed)" },
    chilli: { svg: "chilli", height: :medium, feeding: "Every 2 weeks once the flowers appear (tomato feed)" },
    herb: { svg: "basil", height: :medium, feeding: "Little: a weak liquid feed once a month" },
    woody_herb: { svg: "woody-herb", height: :medium, feeding: "Hardly ever: poor, dry soil gives the best flavour" },
    feathery_herb: { svg: "feathery-herb", height: :medium, feeding: "Little: a weak liquid feed once a month" },
    notched: { svg: "rocket", height: :short, feeding: "Not needed: fresh compost is enough" },
    soft_leafy: { svg: "lettuce", height: :short, feeding: "Every 2–3 weeks with a leafy-green feed" },
    root: { svg: "root", height: :short, feeding: "Not needed: too much feed grows leaves, not roots" },
    potato: { svg: "potato", height: :medium, feeding: "Every 2 weeks once the leaves are up (general feed)" },
    bulb: { svg: "bulb", height: :medium, feeding: "Little: once in spring is enough" },
    climbing: { svg: "climbing", height: :tall, feeding: "Rarely: beans and peas feed themselves" },
    squash: { svg: "squash", height: :medium, feeding: "Every week once the fruits start" },
    berry: { svg: "strawberry", height: :short, feeding: "Every 2 weeks once the flowers appear (tomato feed)" },
    berry_bush: { svg: "berry-bush", height: :medium, feeding: "Once in spring with a berry feed" },
    rhubarb: { svg: "rhubarb", height: :medium, feeding: "Once in spring: a thick layer of compost" },
    sweetcorn: { svg: "sweetcorn", height: :tall, feeding: "Every 2 weeks once the plants are knee-high" },
    mushroom: { svg: "mushroom", height: :short, feeding: "Not needed: the kit feeds them, just mist daily" },
    sprout: { svg: "sprout", height: :short, feeding: "Not needed yet" },
    generic: { svg: "generic", height: :medium, feeding: "Every few weeks with a general feed" }
  }.freeze

  # The catalog's crops (db/seeds/crops.rb, all 40) -> [family, fruit colour]. :generic is only the fallback for
  # crops added later (spec/helpers/garden_plants_helper_spec.rb checks every seeded crop has its own family).
  # The fruit colour paints the fruit, root or bulb (--sm-fruit-<colour> in config/_tokens.scss).
  CROP_FAMILIES = {
    "Cherry Tomato" => %i[tomato red],
    "Aubergine" => %i[aubergine purple], "Sweet Pepper" => %i[pepper yellow], "Chilli Pepper" => %i[chilli red],
    "Basil" => [:herb], "Parsley" => [:herb], "Mint" => [:herb], "Coriander" => [:herb], "Oregano" => [:herb],
    "Thyme" => [:woody_herb], "Rosemary" => [:woody_herb], "Dill" => [:feathery_herb],
    "Rocket" => [:notched],
    "Lettuce" => [:soft_leafy], "Baby Spinach" => [:soft_leafy], "Swiss Chard" => [:soft_leafy],
    "Kale" => [:soft_leafy], "Pak Choi" => [:soft_leafy],
    # Eaten as tiny seedlings, so they always look like sprouts
    "Microgreens" => [:sprout], "Pea Shoots" => [:sprout], "Garden Cress" => [:sprout],
    "Radish" => %i[root pink], "Carrot" => %i[root orange], "Beetroot" => %i[root purple],
    "Potato (grow bag)" => %i[potato tan],
    "Spring Onion" => %i[bulb white], "Garlic" => %i[bulb cream], "Chives" => %i[bulb green],
    "Bush Beans" => %i[climbing green], "Climbing Beans" => %i[climbing green],
    "Sugar Snap Peas" => %i[climbing green], "Broad Beans" => %i[climbing green],
    "Courgette" => %i[squash dark_green], "Snack Cucumber" => %i[squash green],
    "Strawberries" => %i[berry red], "Blueberries" => %i[berry_bush blue], "Raspberries" => %i[berry_bush pink],
    "Rhubarb" => %i[rhubarb red], "Sweetcorn" => %i[sweetcorn yellow], "Oyster Mushrooms" => %i[mushroom cream]
  }.freeze

  # The drawings, read once (they're inlined, not <img>, so the CSS can sway the plant and move its fruit)
  # Drawn from the bottom (xMidYMax), so a plant squeezed into a narrow spot still stands on the soil.
  PLANT_SVGS = Hash.new do |svgs, name|
    svg = Rails.root.join("app/assets/images/garden/#{name}.svg").read.strip
    svgs[name] = svg.sub("<svg ", '<svg preserveAspectRatio="xMidYMax meet" ').freeze
  end

  # The roots under every crop in the planter (app/assets/images/garden/roots-fibrous.svg), read once. Hung from
  # the top (xMidYMin), so scaling them with the growth makes them reach further down from the stem.
  ROOTS_SVG = Rails.root.join("app/assets/images/garden/roots-fibrous.svg").read.strip
                   .sub("<svg ", '<svg preserveAspectRatio="xMidYMin meet" ').freeze

  def garden_roots_svg
    ROOTS_SVG.html_safe # safe: our own file in app/assets
  end

  # The family a crop is drawn as. A seedling is always a small sprout.
  def garden_family(crop_name, seedling: false)
    key, fruit = seedling ? [:sprout] : CROP_FAMILIES.fetch(crop_name, [:generic])
    FAMILIES.fetch(key).merge(key: key, fruit: fruit)
  end

  def garden_plant_svg(name)
    PLANT_SVGS[name].html_safe # safe: our own files in app/assets
  end

  # The plant's needs for its popover (components/fact_list items), from what the crop already knows.
  # Water and feeding are a sentence each, so they go under the label (note:) instead of on the right.
  # low_sun: the space gets less sun than the crop wants (LiveGarden), said in amber under "Sun".
  def garden_needs(crop, low_sun: false)
    [
      { icon: :droplet, label: "Water", value: nil, note: first_sentence(crop.watering) || "Keep the soil just moist" },
      { icon: :sun, label: "Sun",
        value: crop.sun_hours_min.present? ? "#{format('%g', crop.sun_hours_min)} h of direct sun" : "Bright light",
        note: ("More than your space gets" if low_sun), note_variant: (:warn if low_sun) },
      { icon: :leaf, label: "Feeding", value: nil, note: garden_family(crop.name)[:feeding] },
      { icon: :thermometer, label: "Temperature", value: temperature_range(crop) }
    ]
  end

  # Everything spaces/_live_garden_plant needs for one crop (one of LiveGarden's crops).
  # view (:planter or :balcony) keeps the popover ids apart: balcony cards also draw the planter for phones.
  def garden_plant_locals(crop, index:, space_id:, view: :planter)
    family = garden_family(crop[:name], seedling: crop[:seedling])
    {
      name: crop[:name], family: family, percent: crop[:percent].to_i, ready: crop[:ready], picked: crop[:picked],
      fruiting: crop[:fruiting],
      days_text: garden_days_text(ready: crop[:ready], days_left: crop[:days_left], picked: crop[:picked]),
      path: planting_path(crop[:planting]), stage: planting_badge(crop[:planting]),
      overdue: garden_overdue(crop[:overdue_task]), needs: garden_needs(crop[:crop], low_sun: crop[:low_sun]),
      popover_id: "live-garden-#{space_id}-#{view}-plant-#{crop[:planting].id}", sway: garden_sway(index)
    }
  end

  private

  # The missed task the red ! bubble opens
  def garden_overdue(task)
    task && { path: task_path(task), title: task.title }
  end

  # Each plant sways at its own pace (4–6 s) and starts at its own moment, so they don't move together
  def garden_sway(index)
    { duration: (4 + ((index * 0.7) % 2)).round(1), delay: -((index * 1.3) % 4).round(1) }
  end

  def first_sentence(text)
    sentence = text.to_s.strip.split(/(?<=[.!?])\s+/).first
    sentence.present? ? truncate(sentence, length: 90) : nil
  end

  def temperature_range(crop)
    return "Mild weather" if crop.min_temp_c.nil? && crop.max_temp_c.nil?
    return "Above #{crop.min_temp_c} °C" if crop.max_temp_c.nil?
    return "Below #{crop.max_temp_c} °C" if crop.min_temp_c.nil?

    "#{crop.min_temp_c}–#{crop.max_temp_c} °C"
  end
end
