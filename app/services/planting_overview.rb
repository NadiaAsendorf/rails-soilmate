# Everything the planting page shows about one crop in a plan.
#
#   PlantingOverview.new(planting).call
#   # => { percent: 50, days_left: 40, total_days: 80,
#   #      timeline: [{ stage: "seedling", date:, state: :done }, ...],
#   #      next_tasks: [...], next_tasks_by_day: [[date, [tasks]], ...],
#   #      harvested_g: 500, expected_g: 4000, money_saved_cents: 350,
#   #      impact: { actual: { harvest_g:, money_saved_cents:, co2_saved_g:, plastic_saved_g: }, expected: {...} },
#   #      sun: { needed: 6, available: 6.5, ok: true },
#   #      quantity: { plants: 9, spacing_cm: 20, text: "About 9 plants..." } (see PlantingQuantity) }
class PlantingOverview
  # When each stage roughly starts, as a share of the days from planting to first harvest
  STAGE_STARTS = { "seedling" => 0.0, "growing" => 0.25, "fruiting" => 0.6, "harvesting" => 1.0 }.freeze
  NEXT_TASKS_SHOWN = 5

  def initialize(planting, today: Date.today)
    @planting = planting
    @crop = planting.crop
    @today = today
  end

  def call
    {
      percent: percent, days_left: days_left, total_days: total_days, timeline: timeline, sun: sun,
      next_tasks: next_tasks, quantity: PlantingQuantity.new(@planting).call,
      next_tasks_by_day: next_tasks.group_by(&:due_on).to_a,
      harvested_g: harvests.sum(&:weight_g),
      expected_g: PlanEstimates.harvest_g(@planting),
      money_saved_cents: harvests.sum(&:money_saved_cents),
      impact: { actual: actual_impact, expected: expected_impact },
      indoors: IndoorAdvice.new(@planting, today: @today).call
    }
  end

  private

  # How far it is from planting day to the expected first harvest (0-100)
  def percent
    return 0 if planted_on.nil? || harvest_on.nil?
    return 100 if harvest_on <= planted_on

    ((@today - planted_on).to_f * 100 / (harvest_on - planted_on)).round.clamp(0, 100)
  end

  def days_left
    return nil if harvest_on.nil?

    [(harvest_on - @today).to_i, 0].max
  end

  # Days from planting to the expected first harvest
  def total_days
    return nil if planted_on.nil? || harvest_on.nil?

    [(harvest_on - planted_on).to_i, 0].max
  end

  # What was picked and saved so far (the same maths as Harvest)
  def actual_impact
    {
      harvest_g: harvests.sum(&:weight_g), money_saved_cents: harvests.sum(&:money_saved_cents),
      co2_saved_g: harvests.sum(&:co2_saved_g), plastic_saved_g: harvests.sum(&:plastic_saved_g)
    }
  end

  # What this crop should give this season (the same maths as PlanEstimates)
  def expected_impact
    grams = PlanEstimates.harvest_g(@planting)
    per_kg = ->(factor) { (grams * factor.to_i / 1000.0).round }
    {
      harvest_g: grams, money_saved_cents: per_kg.call(@crop.price_cents_per_kg),
      co2_saved_g: per_kg.call(@crop.co2_g_per_kg), plastic_saved_g: per_kg.call(@crop.plastic_g_per_kg)
    }
  end

  # Only fruiting crops (tomatoes, peppers...) have a fruiting stage
  def stages
    @crop.category == "fruit" ? STAGE_STARTS.keys : STAGE_STARTS.keys - ["fruiting"]
  end

  def timeline
    current = stages.index(@planting.stage) || stages.size # "done" = all stages done
    stages.each_with_index.map do |stage, index|
      state = if index < current then :done
              elsif index == current then :current
              else :upcoming
              end
      { stage: stage, date: stage_date(stage), state: state }
    end
  end

  def stage_date(stage)
    return nil if planted_on.nil? || harvest_on.nil?

    planted_on + ((harvest_on - planted_on) * STAGE_STARTS[stage]).round
  end

  def next_tasks
    @next_tasks ||= @planting.tasks.pending.where(due_on: @today..).includes(:guide_steps)
                             .order(:due_on, :id).limit(NEXT_TASKS_SHOWN).to_a
  end

  def harvests
    @harvests ||= @planting.harvests.to_a
  end

  def sun
    available = @planting.plan.space.sun_hours_per_day&.to_f
    needed = @crop.sun_hours_min&.to_f
    ok = available.nil? || needed.nil? || available >= needed
    { needed: needed, available: available, ok: ok }
  end

  def planted_on = @planting.planted_on
  def harvest_on = @planting.expected_harvest_on
end
