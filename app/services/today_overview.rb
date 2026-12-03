# Everything the Today screen shows about today's tasks, for one plan or the active
# plans of all the user's spaces (grouped by space, so nothing hides behind a switch).
#
#   TodayOverview.new(current_user.plans.active).call
#   # => { tasks: [...], groups: [{ space:, tasks:, remaining_count: }],
#   #      done_count: 3, total_count: 5, remaining_count: 2, done_percent: 60,
#   #      on_track: true, missed_tasks: [...], week: [{ date:, tasks: }] (next 7 days),
#   #      ready_plantings: [...], estimated_harvest_g: 4200 }
#
# Skipped tasks are left out. "On track" means nothing missed (see Task.missed).
class TodayOverview
  def initialize(plans, today: Date.today)
    @plans = Array(plans) # one plan works too
    @today = today
  end

  def call
    tasks = todays_tasks.to_a
    missed = missed_tasks
    task_counts(tasks).merge(groups: groups(tasks), on_track: missed.empty?, missed_tasks: missed, week: week,
                             ready_plantings: ready_plantings,
                             estimated_harvest_g: @plans.sum { |plan| plan.estimated_harvest_g.to_i })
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

  # One group per space that has something to do today, in the order of the plans
  def groups(tasks)
    @plans.filter_map do |plan|
      plan_tasks = tasks.select { |task| task.plan_id == plan.id }
      next if plan_tasks.empty?

      { space: plan.space, tasks: plan_tasks, remaining_count: plan_tasks.count { |task| !task.done? } }
    end
  end

  # Tasks from the last days that still matter (not waterings or weather alerts)
  def missed_tasks
    with_details(Task.where(plan: @plans).missed(@today)).to_a
  end

  # The next 7 days, each with its tasks (empty days too, so the week reads like a calendar)
  def week
    days = (@today + 1)..(@today + 7)
    tasks = with_details(Task.where(plan: @plans, due_on: days).where.not(status: "skipped"))
            .order(:due_on, :created_at).group_by(&:due_on)
    days.map { |date| { date: date, tasks: tasks.fetch(date, []) } }
  end

  # Crops to harvest: marked "ready to pick", or past their expected first harvest
  def ready_plantings
    plantings = Planting.where(plan: @plans).includes(:crop, plan: :space).where.not(stage: "done")
    plantings.where(stage: "harvesting").or(plantings.where(expected_harvest_on: ..@today)).to_a
  end

  def todays_tasks
    with_details(Task.where(plan: @plans, due_on: @today).where.not(status: "skipped")).order(:created_at)
  end

  # What the task cards and rows show: steps, crop and space
  def with_details(tasks)
    tasks.includes(:guide_steps, planting: :crop, plan: :space)
  end
end
