# Everything the Today screen shows about today's tasks, for one plan or the active
# plans of all the user's spaces (grouped by space, so nothing hides behind a switch).
#
#   TodayOverview.new(current_user.plans.active).call
#   # => { tasks: [...], groups: [{ space:, tasks:, remaining_count: }],
#   #      done_count: 3, total_count: 5, remaining_count: 2, minutes_left: 15, done_percent: 60,
#   #      missed_tasks: [...],
#   #      ready_plantings: [...], estimated_harvest_g: 4200 }
#
# Skipped tasks and weather alerts are left out (alerts are notifications: the bell).
# Missed tasks: see Task.missed.
class TodayOverview
  # away: the gardener's trip (User#away_dates): tasks in those days are paused, never missed
  def initialize(plans, today: Date.today, away: nil)
    @plans = Array(plans) # one plan works too
    @today = today
    @away = away
  end

  def call
    tasks = by_crop(todays_tasks.to_a)
    task_counts(tasks).merge(groups: groups(tasks), missed_tasks: missed_tasks,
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
      minutes_left: tasks.reject(&:done?).sum { |task| task.duration_min.to_i },
      done_percent: tasks.empty? ? 0 : done * 100 / tasks.size
    }
  end

  # One group per space that has something to do today, in the order of the plans
  def groups(tasks)
    @plans.filter_map do |plan|
      plan_tasks = tasks.select { |task| task.plan_id == plan.id }
      next if plan_tasks.empty?

      { space: plan.space, tasks: plan_tasks, crops: per_crop(plan_tasks),
        remaining_count: plan_tasks.count { |task| !task.done? } }
    end
  end

  # Tasks from the last days that still matter (not waterings or weather alerts)
  # Tasks from days the gardener was away don't count: they were paused
  def missed_tasks
    tasks = with_details(Task.where(plan: @plans).missed(@today)).to_a
    @away ? tasks.reject { |task| @away.cover?(task.due_on) } : tasks
  end

  # Crops to harvest: marked "ready to pick", or past their expected first harvest
  def ready_plantings
    plantings = Planting.where(plan: @plans).includes(:crop, plan: :space).where.not(stage: "done")
    plantings.where(stage: "harvesting").or(plantings.where(expected_harvest_on: ..@today)).to_a
  end

  def todays_tasks
    tasks = Task.where(plan: @plans, due_on: @today).where.not(status: "skipped").where.not(kind: "weather_alert")
    with_details(tasks).order(:created_at)
  end

  # The supplies task first (nothing grows without the seeds), then a crop's tasks side by side, crops A to Z,
  # other tasks without a crop last (sort_by keeps it stable with the index)
  def by_crop(tasks)
    tasks.each_with_index.sort_by { |task, index| crop_order(task) + [index] }.map(&:first)
  end

  def crop_order(task)
    [crop_rank(task), task.planting&.crop&.name.to_s, task.planting_id.to_i]
  end

  def crop_rank(task)
    return 0 if task.supplies?

    task.planting ? 1 : 2
  end

  # One list per crop (one card on Today), in the order above; a task without a crop is a list of its own
  def per_crop(tasks)
    tasks.chunk_while { |task, after| task.planting_id && task.planting_id == after.planting_id }.to_a
  end

  # What the task cards and rows show: steps, crop and space
  def with_details(tasks)
    tasks.includes(:guide_steps, planting: :crop, plan: :space)
  end
end
