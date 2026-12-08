# "Change my plan": saves a changed proposal into the plan that is already running, instead of
# starting over (PlanBuilder). Crops that stay keep their stage, tasks and harvests (only their
# area follows the proposal); new crops get their first tasks (buy, sow) and weeks of care;
# crops taken out stop: their open tasks go, and they go too unless they were already picked
# (then they stay as done, so their harvests still count in Impact).
#
#   PlanUpdater.new(plan).call(
#     title: "Herbs and cucumber", summary: "...",
#     plantings: [{ crop: basil, area_m2: 2 }, { crop: cucumber, area_m2: 2 }]
#   ) # => the same plan, updated
class PlanUpdater
  def initialize(plan, today: Date.today)
    @plan = plan
    @today = today
  end

  def call(title:, summary:, plantings:)
    added = Plan.transaction do
      current = growing_plantings.index_by(&:crop_id)
      new_ones = plantings.filter_map { |wanted| keep_or_add(current.delete(wanted[:crop].id), wanted) }
      current.each_value { |planting| take_out(planting) } # what's left was taken out of the plan

      @plan.plantings.reset
      @plan.update!(title: title, summary: summary, **PlanEstimates.new(@plan).call)
      new_ones
    end

    plan_new_crops(added)
    @plan
  end

  private

  # A crop already growing only gets its new area; a new crop is planted today (returned, to plan its tasks)
  def keep_or_add(existing, wanted)
    crop = wanted[:crop]
    if existing
      existing.update!(area_m2: crop.fit_area(wanted[:area_m2]))
      nil # not new
    else
      @plan.plantings.create!(PlanBuilder.planting_attributes(crop, wanted[:area_m2], @today))
    end
  end

  # Crops still in the ground: done or died ones are history and never change
  def growing_plantings
    @plan.plantings.includes(:crop).reject { |planting| planting.done? || planting.died? }
  end

  def take_out(planting)
    planting.tasks.pending.destroy_all
    if planting.harvests.exists?
      planting.update!(stage: "done")
    else
      planting.destroy!
    end
  end

  # Like PlanBuilder: day 1 at once, the weeks of care in the background (the AI can be slow)
  def plan_new_crops(added)
    return if added.empty?

    CareTaskPlanner.new(@plan, today: @today, plantings: added).start
    CareTaskPlanJob.perform_later(@plan, @today, added.map(&:id))
  end
end
