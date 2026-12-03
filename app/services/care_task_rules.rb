# Care tasks for the next three weeks, from simple rules and the crop's own
# guidance (care_tip, watch_out, ready_sign). Used when the AI isn't available.
#
#   CareTaskRules.new(planting, today: Date.today).call
#   # => [{ title: "Sow the basil", due_on:, kind:, ..., steps: [{ title:, body: }, ...] }, ...]
#
# Only builds the list; CareTaskPlanner saves it.
class CareTaskRules
  HORIZON_DAYS = 21
  WATERING_DAYS = [2, 4, 6, 10, 14, 18].freeze         # after sowing today (sowing includes a first watering)
  GROWING_WATERING_DAYS = [0, 3, 6, 10, 14, 18].freeze # for a crop that is already growing
  TIP_DAY = 5
  CHECK_DAY = 8
  DEFAULTS = { kind: "care", priority: "normal", time_of_day: "morning", duration_min: 10 }.freeze

  def initialize(planting, today: Date.today)
    @planting = planting
    @crop = planting.crop
    @name = planting.crop.name.downcase
    @today = today
  end

  def call
    [sowing, tip, problem_check, ready_check].compact + watering
  end

  private

  # Planted today (or not yet): this plan sows it
  def sowing_now?
    @planting.planted_on.nil? || @planting.planted_on >= @today
  end

  # Sow the seeds, or plant young plants, with the amounts from PlantingQuantity
  def sowing
    return nil unless sowing_now?
    return planting_out if @crop.start_with_young_plants?

    task("Sow the #{@name}", 0, with_amount("Sow the seeds and water gently."),
         priority: "important", duration_min: 15, steps: [
           step("Prepare the pot", "Fill the pot with moist potting soil, up to about 2 cm below the rim."),
           step("Sow", "Sow the seeds as deep as two or three times their size#{spacing_hint}. " \
                       "Very fine seeds just go on top."),
           step("Water gently", "Water with a fine spray so the seeds don't wash away.",
                tip: "Keep the soil moist, never soaking, until the seedlings appear.")
         ])
  end

  def planting_out
    task("Plant the #{@name}", 0, with_amount("Plant the young plants and water them well."),
         priority: "important", duration_min: 20, steps: [
           step("Prepare the pot", "Fill the pot with moist potting soil, up to about 3 cm below the rim."),
           step("Plant at the same depth", "Dig a hole as big as the root ball#{spacing_hint}, put the plant in " \
                                           "as deep as it was in its pot and press the soil down gently."),
           step("Water well", "Water slowly until it runs out of the bottom.",
                tip: "Plant in the evening or on a cloudy day, so the plants settle in before strong sun.")
         ])
  end

  def quantity
    @quantity ||= PlantingQuantity.new(@planting).call
  end

  # "About 9 plants, 20 cm apart. Sow 2 seeds per spot... Sow the seeds and water gently."
  def with_amount(text)
    [quantity&.dig(:text), text].compact.join(" ")
  end

  def spacing_hint
    quantity ? ", #{quantity[:spacing_cm]} cm apart" : ""
  end

  def watering
    (sowing_now? ? WATERING_DAYS : GROWING_WATERING_DAYS).map do |day|
      task("Water the #{@name}", day, "Water at the base when the top 2 cm of soil feel dry.",
           kind: "watering", duration_min: 5, steps: [
             step("Check the soil", "Push a finger 2 cm into the soil. Dry? Time to water. Still damp? Skip it today."),
             step("Water at the base", "Water slowly at the base of the plant until a little runs out of the bottom.",
                  tip: "Water in the morning, so the leaves dry before the night.")
           ])
    end
  end

  def tip
    return nil if @crop.care_tip.blank?

    task("This week's tip for your #{@name}", TIP_DAY, @crop.care_tip,
         duration_min: 5, steps: [step("Do this", @crop.care_tip)])
  end

  def problem_check
    return nil if @crop.watch_out.blank?

    task("Check your #{@name} for problems", CHECK_DAY, "A quick look now saves the plant later.",
         kind: "maintenance", duration_min: 10, steps: [
           step("Look closely", "Check the tops and undersides of the leaves, the stems and the soil."),
           step("What to look for", @crop.watch_out,
                warning: "Remove damaged leaves early, before the problem spreads.")
         ])
  end

  def ready_check
    harvest_on = @planting.expected_harvest_on
    return nil if harvest_on.nil? || @crop.ready_sign.blank?

    day = (harvest_on - @today).to_i
    return nil unless day.between?(0, HORIZON_DAYS)

    task("Is your #{@name} ready to pick?", day, @crop.ready_sign, priority: "important", duration_min: 10, steps: [
           step("Is it ready?", @crop.ready_sign),
           step("Pick and log it", "Pick what's ready, then tap Log harvest so your impact numbers update.",
                tip: "Pick in the morning, when the plants are full of water.")
         ])
  end

  # options: kind, priority, duration_min (see DEFAULTS)
  def task(title, day, description, steps:, **options)
    DEFAULTS.merge(options).merge(planting: @planting, title: title, description: description,
                                  due_on: @today + day, steps: steps)
  end

  def step(title, body, tip: nil, warning: nil)
    callout_kind = if tip then "tip"
                   elsif warning then "warning"
                   end
    { title: title, body: body, callout_kind: callout_kind, callout_text: tip || warning }
  end
end
