# Everything the Today screen shows about a plan's tasks for one day.
#
#   TodayOverview.new(plan).call
#   # => { tasks: [...], done_count: 3, total_count: 5, remaining_count: 2,
#   #      done_percent: 60, on_track: true, ready_plantings: [...] }
#
# Skipped tasks are left out. "On track" means no pending task from an earlier day.
class TodayOverview
  def initialize(plan, today: Date.today)
    @plan = plan
    @today = today
  end

  def call
    task_counts(todays_tasks.to_a).merge(on_track: on_track?, ready_plantings: ready_plantings)
  end

  private

  def task_counts(tasks)
    done = tasks.count(&:done?)
    {
      tasks: tasks,
      done_count: done,
      total_count: tasks.size,
      remaining_count: tasks.size - done,
      done_percent: tasks.empty? ? 0 : done * 100 / tasks.size
    }
  end

  # No pending task left over from an earlier day
  def on_track?
    !@plan.tasks.pending.where(due_on: ...@today).exists?
  end

  # Crops to harvest: marked "ready to pick", or past their expected first harvest
  def ready_plantings
    plantings = @plan.plantings.includes(:crop).where.not(stage: "done")
    plantings.where(stage: "harvesting").or(plantings.where(expected_harvest_on: ..@today)).to_a
  end

  def todays_tasks
    @plan.tasks.where(due_on: @today).where.not(status: "skipped")
         .includes(:guide_steps, planting: :crop).order(:created_at)
  end
end
