# We store grams and cents in the database; these helpers turn them into
# the kg and € that people read on the page.
module ImpactHelper
  def grams_as_kg(grams)
    kilos = number_with_precision(grams.to_i / 1000.0, precision: 1, strip_insignificant_zeros: true)
    "#{kilos} kg"
  end

  def cents_as_euros(cents)
    whole_euros = (cents.to_i % 100).zero?
    number_to_currency(cents.to_i / 100.0, unit: "€", format: "%u%n", strip_insignificant_zeros: whole_euros)
  end
end
