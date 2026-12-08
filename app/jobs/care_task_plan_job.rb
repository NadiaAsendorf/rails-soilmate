# Plans the weeks of care for a new plan (CareTaskPlanner#care), started by PlanBuilder,
# or only for the crops added to a running plan (planting_ids, from PlanUpdater).
# A job, because asking the AI can take longer than Heroku lets a page load (30 seconds).
class CareTaskPlanJob < ApplicationJob
  queue_as :default

  def perform(plan, today, planting_ids = nil)
    if planting_ids
      CareTaskPlanner.new(plan, today: today, plantings: plan.plantings.where(id: planting_ids).to_a).care
    else
      CareTaskPlanner.new(plan, today: today).care
    end
  end
end
