# We store grams and cents in the database; these helpers turn them into
# the kg and € that people read on the page.
module ImpactHelper
  def grams_as_kg(grams)
    kilos = number_with_precision(grams.to_i / 1000.0, precision: 1, strip_insignificant_zeros: true)
    "#{kilos} kg"
  end

  # Width of a progress bar, from 0 to 100
  def progress_percent(actual, expected)
    return 0 if expected.to_i.zero?

    [(actual.to_i * 100.0 / expected).round, 100].min
  end

  # Crops you pick several of, said in the plural ("your own cherry tomatoes"); the others stay as they are
  CROP_PLURALS = {
    "Cherry Tomato" => "cherry tomatoes", "Chilli Pepper" => "chilli peppers", "Sweet Pepper" => "sweet peppers",
    "Aubergine" => "aubergines", "Radish" => "radishes", "Carrot" => "carrots", "Potato (grow bag)" => "potatoes",
    "Spring Onion" => "spring onions", "Courgette" => "courgettes", "Snack Cucumber" => "snack cucumbers"
  }.freeze

  # "cherry tomatoes", "basil", "potatoes" (no "(grow bag)")
  def harvest_crop_noun(crop_name)
    CROP_PLURALS.fetch(crop_name) { crop_name.sub(/\s*\(.*\)\z/, "").downcase }
  end

  # Locals for components/celebration, from HarvestCelebration
  def celebration_locals(celebration)
    family = garden_family(celebration[:crop_name])
    season = celebration[:season]
    {
      title: "You just grew your own #{harvest_crop_noun(celebration[:crop_name])}",
      drawing: { key: family[:key], svg: family[:svg], fruit: family[:fruit] },
      badge: ("First harvest!" if celebration[:first]),
      items: celebration_items(celebration),
      season: "#{grams_short(season[:harvest_g])} picked · #{cents_as_euros(season[:money_saved_cents])} saved · " \
              "#{grams_short(season[:co2_saved_g])} CO₂ avoided"
    }
  end

  def cents_as_euros(cents)
    whole_euros = (cents.to_i % 100).zero?
    number_to_currency(cents.to_i / 100.0, unit: "€", format: "%u%n", strip_insignificant_zeros: whole_euros)
  end

  # Rows for components/fact_list: CO₂, groceries and plastic, each "of … expected" (Impact's "This season").
  # harvest: true starts with the kilos picked (used for each space on its own).
  IMPACT_ROWS = [
    [:sprout, "Picked", :harvest_g], [:leaf, "CO₂ saved", :co2_saved_g],
    [:coin, "Saved on groceries", :money_saved_cents], [:bag, "Plastic avoided", :plastic_saved_g]
  ].freeze

  def impact_fact_items(actual, expected, harvest: false)
    rows = harvest ? IMPACT_ROWS : IMPACT_ROWS.drop(1)
    rows.map do |icon, label, key|
      { icon: icon, label: label, value: impact_amount(key, actual[key]),
        note: "of #{impact_amount(key, expected[key])} expected" }
    end
  end

  # Money is in cents, everything else in grams
  def impact_amount(key, value)
    key == :money_saved_cents ? cents_as_euros(value) : grams_as_kg(value)
  end

  private

  # What was picked, then what it saved, with fun comparisons (like not driving 0.5 km)
  def celebration_items(celebration)
    km = number_with_precision(celebration[:car_km], precision: 1, strip_insignificant_zeros: true)
    [
      { icon: :basket, label: "Picked",
        value: "#{grams_short(celebration[:weight_g])} of #{harvest_crop_noun(celebration[:crop_name])}" },
      { icon: :coin, label: "Saved on groceries", value: cents_as_euros(celebration[:money_saved_cents]) },
      { icon: :leaf, label: "CO₂ avoided", value: "≈ #{grams_short(celebration[:co2_saved_g])}",
        note: "like not driving #{km} km" },
      { icon: :bag, label: "Plastic avoided", value: "≈ #{grams_short(celebration[:plastic_saved_g])}",
        note: "about #{pluralize(celebration[:punnets], 'plastic punnet')}" }
    ]
  end
end
