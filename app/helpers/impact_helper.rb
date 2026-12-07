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

  # Locals for components/celebration, from HarvestCelebration
  def celebration_locals(celebration)
    level = celebration[:level]
    {
      message: "You picked #{grams_short(celebration[:weight_g])} of #{celebration[:crop_name].downcase}.",
      badge: celebration_badge(celebration),
      items: celebration_items(celebration),
      level_name: level[:name], level_percent: level[:percent],
      level_text: level_text(celebration[:total_g], level)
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

  # What the harvest saved, with fun comparisons (like not driving 0.5 km)
  def celebration_items(celebration)
    km = number_with_precision(celebration[:car_km], precision: 1, strip_insignificant_zeros: true)
    [
      { icon: :coin, label: "Saved on groceries", value: cents_as_euros(celebration[:money_saved_cents]) },
      { icon: :leaf, label: "CO₂ avoided", value: "≈ #{grams_short(celebration[:co2_saved_g])}",
        note: "like not driving #{km} km" },
      { icon: :bag, label: "Plastic avoided", value: "≈ #{grams_short(celebration[:plastic_saved_g])}",
        note: "about #{pluralize(celebration[:punnets], 'plastic punnet')}" }
    ]
  end

  def celebration_badge(celebration)
    return "First harvest!" if celebration[:first]
    return "New level: #{celebration[:level][:name]}!" if celebration[:level_up]

    nil
  end

  # "1.3 kg picked so far · 750 g to Gardener"
  def level_text(total_g, level)
    so_far = "#{grams_as_kg(total_g)} picked so far"
    return "#{so_far} · top level!" unless level[:next_name]

    "#{so_far} · #{grams_short(level[:next_at_g] - total_g)} to #{level[:next_name]}"
  end
end
