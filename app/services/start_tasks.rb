# The first day of a new plan: buy the seeds and supplies (from the ShoppingList), then sow or plant
# every crop with exactly how much (PlantingQuantity). Crops that need warmth start with "Bring it
# indoors" when it's cold outside (IndoorAdvice). Only for crops planted today or later.
#
#   StartTasks.new(plan, plantings, today: Date.today).call
#   # => [{ title: "Get your seeds and supplies", ... }, { title: "Sow the basil", ... }]
#
# Only builds the list; CareTaskPlanner saves it, before the AI or rule-based care tasks.
class StartTasks
  include CareTaskHelpers

  def initialize(plan, plantings, today: Date.today)
    @plan = plan
    @plantings = plantings.select { |planting| planting.planted_on.nil? || planting.planted_on >= today }
    @today = today
  end

  def call
    return [] if @plantings.empty?

    [supplies_task, *@plantings.map { |planting| sow_task(planting) }]
  end

  private

  def supplies_task
    list = ShoppingList.new(@plan.space, @plantings.map { |pl| { crop: pl.crop, area_m2: pl.area_m2 } }).call
    task_for(nil, "Get your seeds and supplies", @today, "Everything you need before you sow, from your shopping list.",
             kind: "maintenance", priority: "important", time_of_day: "anytime", duration_min: 30, steps: [
               step("Seeds and plants", shopping_text(list[:plants])),
               step("Supplies", shopping_text(list[:supplies]),
                    tip: "The full list is on My Space, under Shopping list. Skip what you already have.")
             ])
  end

  # "Basil: 1 packet of seeds · Watering can: 1"
  def shopping_text(items)
    items.map { |item| "#{item[:name]}: #{item[:amount]}" }.join(" · ")
  end

  def sow_task(planting)
    quantity = PlantingQuantity.new(planting).call
    indoors = IndoorAdvice.new(planting, today: @today).call
    steps = planting.crop.start_with_young_plants? ? planting_steps(quantity) : sowing_steps(quantity)
    steps.unshift(step("Bring it indoors", indoors[:text])) if indoors
    verb = planting.crop.start_with_young_plants? ? "Plant" : "Sow"
    ending = verb == "Plant" ? "Plant the young plants and water them well." : "Sow the seeds and water gently."
    description = [quantity&.dig(:text), ending].compact.join(" ")
    task_for(planting, "#{verb} the #{planting.crop.name.downcase}", @today, description,
             priority: "important", duration_min: (verb == "Plant" ? 20 : 15), steps: steps)
  end

  def sowing_steps(quantity)
    [step("Prepare the pot", "Fill the pot with moist potting soil, up to about 2 cm below the rim."),
     step("Sow", "Sow the seeds as deep as two or three times their size#{spacing_hint(quantity)}. " \
                 "Very fine seeds just go on top."),
     step("Water gently", "Water with a fine spray so the seeds don't wash away.",
          tip: "Keep the soil moist, never soaking, until the seedlings appear.")]
  end

  def planting_steps(quantity)
    [step("Prepare the pot", "Fill the pot with moist potting soil, up to about 3 cm below the rim."),
     step("Plant at the same depth", "Dig a hole as big as the root ball#{spacing_hint(quantity)}, put the plant in " \
                                     "as deep as it was in its pot and press the soil down gently."),
     step("Water well", "Water slowly until it runs out of the bottom.",
          tip: "Plant in the evening or on a cloudy day, so the plants settle in before strong sun.")]
  end

  def spacing_hint(quantity)
    quantity ? ", #{quantity[:spacing_cm]} cm apart" : ""
  end
end
