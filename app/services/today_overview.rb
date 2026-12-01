# Everything the Today screen shows about a plan's tasks for one day.
#
#   TodayOverview.new(plan).call
#   # => { tasks: [...], done_count: 3, total_count: 5, remaining_count: 2,
#   #      done_percent: 60, on_track: true }
#
# Skipped tasks are left out. "On track" means no pending task from an earlier day.
class TodayOverview
  def initialize(plan, today: Date.today)
    @plan = plan
    @today = today
  end

  def call
    tasks = todays_tasks.to_a
    done = tasks.count(&:done?)

    {
      tasks: tasks,
      done_count: done,
      total_count: tasks.size,
      remaining_count: tasks.size - done,
      done_percent: tasks.empty? ? 0 : done * 100 / tasks.size,
      on_track: !@plan.tasks.pending.where(due_on: ...@today).exists?
    }
  end

  private

  def todays_tasks
    @plan.tasks.where(due_on: @today).where.not(status: "skipped")
         .includes(planting: :crop).order(:created_at)
  end
end
