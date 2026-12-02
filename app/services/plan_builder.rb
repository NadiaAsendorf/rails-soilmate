# Turns chosen crops into a saved plan: plantings on their areas, a first week
# of tasks, and the impact estimates. Doesn't decide WHICH crops; that's done by
# PlanGenerator (one click) or by approving a proposal in a planning chat.
#
#   PlanBuilder.new(space).call(
#     title: "Spring on the balcony", summary: "...",
#     plantings: [{ crop: tomato, area_m2: 4 }, { crop: basil, area_m2: 2 }]
#   ) # => saved Plan
class PlanBuilder
  WATERING_DAYS = [2, 4, 6].freeze # days after sowing

  # [{ crop: tomato, area_m2: 3.0 }, { crop: basil, area_m2: 3.0 }]
  def self.even_split(space, crops)
    area = (space.area_m2.to_f / crops.size).round(2)
    crops.map { |crop| { crop: crop, area_m2: area } }
  end

  def initialize(space, today: Date.today)
    @space = space
    @today = today
  end

  # All or nothing: if any planting or task fails, no half-made plan is saved
  def call(title:, summary:, plantings:)
    plan = Plan.new(space: @space, title: title, summary: summary, starts_on: @today)

    Plan.transaction do
      # Only one active plan per space: the new plan replaces the current one
      @space.plans.active.find_each(&:archived!)
      plantings.each { |planting| build_planting(plan, planting[:crop], planting[:area_m2]) }
      plan.assign_attributes(PlanEstimates.new(plan).call)
      plan.save!
      plan.plantings.each { |planting| create_first_week_tasks(plan, planting) }
    end
    plan
  end

  private

  def build_planting(plan, crop, area_m2)
    plan.plantings.build(
      crop: crop,
      area_m2: area_m2,
      planted_on: @today,
      expected_harvest_on: @today + crop.days_to_harvest.to_i
    )
  end

  def create_first_week_tasks(plan, planting)
    create_sowing_task(plan, planting)
    WATERING_DAYS.each { |day| create_watering_task(plan, planting, @today + day) }
  end

  def create_sowing_task(plan, planting)
    plan.tasks.create!(
      planting: planting, title: "Sow the #{planting.crop.name.downcase}", due_on: @today,
      description: "Sow the seeds following the depth on the seed packet and water gently.",
      priority: "important", time_of_day: "morning", duration_min: 15
    )
  end

  def create_watering_task(plan, planting, due_on)
    plan.tasks.create!(
      planting: planting, title: "Water the #{planting.crop.name.downcase}", due_on: due_on,
      description: "Water at the base when the top 2 cm of soil feel dry.",
      kind: "watering", time_of_day: "morning", duration_min: 5
    )
  end
end
