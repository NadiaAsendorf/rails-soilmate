# Turns chosen crops into a saved plan: plantings on their areas and the impact
# estimates, then the first day's tasks; the weeks of care follow in a background job (CareTaskPlanJob).
# Doesn't decide WHICH crops; that's done by PlanGenerator (one click) or by
# approving a proposal in a planning chat.
#
#   PlanBuilder.new(space).call(
#     title: "Spring on the balcony", summary: "...",
#     plantings: [{ crop: tomato, area_m2: 4 }, { crop: basil, area_m2: 2 }]
#   ) # => saved Plan
class PlanBuilder
  # [{ crop: tomato, area_m2: 3.0 }, { crop: basil, area_m2: 3.0 }]
  def self.even_split(space, crops)
    area = (space.planning_area_m2.to_f / crops.size).round(2)
    crops.map { |crop| { crop: crop, area_m2: crop.fit_area(area) } }
  end

  # A new planting's columns; also used by PlanUpdater for crops added to a running plan
  def self.planting_attributes(crop, area_m2, today)
    {
      crop: crop,
      area_m2: crop.fit_area(area_m2), # e.g. pea shoots: a couple of trays, not 2 m²
      planted_on: today,
      expected_harvest_on: today + crop.days_to_harvest.to_i
    }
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
      plantings.each { |wanted| plan.plantings.build(planting_attributes(wanted)) }
      plan.assign_attributes(PlanEstimates.new(plan).call)
      plan.save!
    end
    # After the transaction, so the plan is already safe. Day 1 (buy, sow) is ready at once; the AI can
    # take half a minute for the care, longer than Heroku lets a page load, so a job plans it.
    CareTaskPlanner.new(plan, today: @today).start
    CareTaskPlanJob.perform_later(plan, @today)
    plan
  end

  private

  def planting_attributes(wanted)
    self.class.planting_attributes(wanted[:crop], wanted[:area_m2], @today)
  end
end
