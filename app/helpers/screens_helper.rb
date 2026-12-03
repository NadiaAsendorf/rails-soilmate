# Small text helpers for the Today, My Space and Impact screens.
module ScreensHelper
  SEASONS = %w[Winter Winter Spring Spring Spring Summer Summer Summer Autumn Autumn Autumn Winter].freeze

  def greeting(name, time: Time.current)
    part_of_day = if time.hour < 12 then "morning"
                  elsif time.hour < 18 then "afternoon"
                  else "evening"
                  end
    ["Good #{part_of_day}", name.presence].compact.join(", ")
  end

  # "Spring Cycle". Seasons are flipped south of the equator.
  def season_caption(space, date: Date.today)
    month_index = date.month - 1
    month_index = (month_index + 6) % 12 if space.latitude.to_f.negative?
    "#{SEASONS[month_index]} Cycle"
  end

  # "Berlin • Balcony"
  def space_location(space)
    "#{space.city} • #{space.kind.humanize}"
  end

  # "South-facing balcony in Berlin"
  def space_description(space)
    facing = "#{space.orientation.humanize}-facing" if space.orientation
    [facing, space.kind, "in #{space.city}"].compact.join(" ").upcase_first
  end

  # "6 m² Berlin balcony"
  def space_summary(space)
    [(square_metres(space.area_m2) if space.area_m2), space.city, space.kind].compact.join(" ")
  end

  # "Planted 28 Apr • Growing"
  def planting_meta(planting)
    planted = "Planted #{l(planting.planted_on, format: '%-d %b')}" if planting.planted_on
    [planted, planting.stage.humanize].compact.join(" • ")
  end

  # 6.0 -> "6", 4.25 -> "4.3"
  def square_metres(value)
    "#{number_with_precision(value.to_f, precision: 1, strip_insignificant_zeros: true)} m²"
  end

  # Short weights for tight spots: 320 -> "320 g", 4800 -> "4.8 kg"
  def grams_short(grams)
    grams.to_i < 1000 ? "#{grams.to_i} g" : grams_as_kg(grams)
  end

  # One bar for the components/bar_chart partial: adds the printed value and
  # flags weeks with no harvest (shown as "0" with a short light stub).
  def chart_bar(bar)
    empty = bar[:grams].to_i.zero?
    bar.merge(value: empty ? "0" : grams_short(bar[:grams]), empty: empty)
  end

  # "Cherry Tomato", or just "Tomato" without a variety
  def planting_name(planting)
    [planting.variety, planting.crop.name].compact_blank.join(" ")
  end

  # "Today", "Yesterday", "Tomorrow", "Saturday" (within a week either way), else "12 May"
  def relative_day(date, today: Date.today)
    case (today - date).to_i
    when 0 then "Today"
    when 1 then "Yesterday"
    when -1 then "Tomorrow"
    when 2..6, -6..-2 then date.strftime("%A")
    else l(date, format: "%-d %b")
    end
  end

  # "18 days to first harvest", "Ready to pick"
  def harvest_eta(days_left)
    return "No harvest date yet" if days_left.nil?
    return "Ready to pick" if days_left.zero?

    "#{pluralize(days_left, 'day')} to first harvest"
  end

  # The banner photo of each main screen. To use another photo, put it in
  # app/assets/images (or app/assets/images/crops) and change the name here.
  BANNER_PHOTOS = {
    today: "crops/microgreens.jpg",
    my_space: "my-space.jpg",
    impact: "crops/microgreens.jpg"
  }.freeze

  def banner_photo(screen)
    BANNER_PHOTOS.fetch(screen)
  end

  # "2 adults and 1 kid", or "Not set"
  def household_text(user)
    adults = user.household_adults.to_i
    kids = user.household_kids.to_i
    return "Not set" if adults.zero? && kids.zero?

    [pluralize(adults, "adult"), (pluralize(kids, "kid") if kids.positive?)].compact.join(" and ")
  end

  # The crop's own photo, or the forest photo until someone adds the file
  def crop_photo(crop)
    crop.photo_filenames.find { |name| File.exist?(Rails.root.join("app/assets/images", name)) } || "forest.jpg"
  end

  STAGE_PILLS = {
    "seedling" => ["Seedling", :outline],
    "growing" => ["Growing", nil],
    "fruiting" => ["Fruiting", :warn],
    "harvesting" => ["Ready to pick", :spark],
    "done" => ["Done", :solid]
  }.freeze

  # "Seedling", "Ready to pick"...
  def stage_label(stage)
    STAGE_PILLS.fetch(stage.to_s, [stage.to_s.humanize]).first
  end

  # :pop, :warn... for components that take a variant (card aside, media card badge)
  def stage_variant(stage)
    STAGE_PILLS.fetch(stage.to_s, [nil, nil]).last
  end

  # A coloured pill for a planting's growth stage
  def stage_pill(stage, size: nil)
    text, variant = STAGE_PILLS.fetch(stage.to_s, [stage.to_s.humanize, nil])
    sm_pill text, variant: variant, size: size
  end

  # The crop page's "Growing guide": each kind of advice with its own icon, in the order you grow it.
  # Texts come from db/seeds (crop_lessons.rb, and crop_guides.rb for when it's ready); empty ones
  # are left out. "Watch out for" uses the long problems text (with how to prevent them) when there is one.
  def crop_guide_items(crop)
    [
      [:sprout, "How to sow", crop.how_to_sow, nil], [:droplet, "Watering", crop.watering, nil],
      [:alert, "Watch out for", crop.problems.presence || crop.watch_out, :warn],
      [:check, "Ready to pick when", crop.ready_sign, :pop], [:leaf, "Good neighbours", crop.companions, nil],
      [:bowl, "In the kitchen", crop.in_the_kitchen, nil], [:snowflake, "How to keep it", crop.preserving, nil]
    ].filter_map do |icon, title, text, variant|
      { icon: icon, title: title, text: text, variant: variant } if text.present?
    end
  end
end
