# The lessons of a crop's growing guide, in the order you grow it: how much to plant, how to sow,
# watering, what to watch out for, when it's ready, good neighbours, in the kitchen, how to keep it.
# The crop page shows them as a learning path ("Got it" on each, a badge when all are done).
# Texts that are empty for this crop are left out, so every crop has its own number of lessons.
#
#   lessons = CropLessons.new(crop, PlantingQuantity.new(planting).call)
#   lessons.call # => [{ key: "quantity", title: "How much to plant", text: "About 15 plants..." }, ...]
#   lessons.complete?(planting.learned_lessons) # => true when every lesson was ticked
class CropLessons
  def initialize(crop, quantity)
    @crop = crop
    @quantity = quantity
  end

  def call
    @call ||= [
      ["quantity", "How much to plant", @quantity&.dig(:text)],
      ["sow", "How to sow", @crop.how_to_sow],
      ["watering", "Watering", @crop.watering],
      ["problems", "Watch out for", @crop.problems.presence || @crop.watch_out],
      ["ready", "Ready to pick when", @crop.ready_sign],
      ["companions", "Good neighbours", @crop.companions],
      ["kitchen", "In the kitchen", @crop.in_the_kitchen],
      ["keeping", "How to keep it", @crop.preserving]
    ].filter_map { |key, title, text| { key: key, title: title, text: text } if text.present? }
  end

  def complete?(learned)
    call.all? { |lesson| learned.include?(lesson[:key]) }
  end
end
