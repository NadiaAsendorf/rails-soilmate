# Plans the weeks of care for a new plan (CareTaskPlanner#care), started by PlanBuilder.
# A job, because asking the AI can take longer than Heroku lets a page load (30 seconds).
class CareTaskPlanJob < ApplicationJob
  queue_as :default

  def perform(plan, today)
    CareTaskPlanner.new(plan, today: today).care
  end
end
