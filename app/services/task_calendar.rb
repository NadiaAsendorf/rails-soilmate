# The calendar under Today and on My Space: the next 3 months, week by week (Monday to
# Sunday), with each day's tasks and when crops should be ready to pick.
#
#   TaskCalendar.new(active_plans, from: Date.today).call
#   # => { weeks: [{ starts_on:, ends_on:, days: [{ date:, tasks:, ready: [plantings] }],
#   #                milestones: [{ date:, planting: }],
#   #                task_count:, minutes: }, ...],
#   #      planned_until: Date (the last day with a care task, nil if none) }
#
# Days without tasks or ready crops are left out of a week, so later weeks stay short. Skipped tasks are
# left out; done ones stay (ticked). Care tasks are only planned a few weeks ahead, so the
# later weeks mostly show harvests: planned_until lets the screen say so.
class TaskCalendar
  MONTHS_AHEAD = 3

  def initialize(plans, from: Date.today)
    @plans = Array(plans)
    @from = from
  end

  def call
    { weeks: weeks, planned_until: tasks.map(&:due_on).max }
  end

  private

  def weeks
    first_monday = @from.beginning_of_week(:monday)
    last_day = @from + MONTHS_AHEAD.months
    tasks_by_day = tasks.group_by(&:due_on)

    (first_monday..last_day).step(7).map do |monday|
      week(monday, tasks_by_day)
    end
  end

  def week(monday, tasks_by_day)
    sunday = monday + 6
    days = ([monday, @from].max..sunday).filter_map do |date|
      ready = harvests.select { |planting| planting.expected_harvest_on == date }
      { date: date, tasks: tasks_by_day[date] || [], ready: ready } if tasks_by_day[date] || ready.any?
    end
    week_tasks = days.flat_map { |day| day[:tasks] }
    {
      starts_on: monday, ends_on: sunday, days: days, milestones: milestones(monday..sunday),
      task_count: week_tasks.size, minutes: week_tasks.sum { |task| task.duration_min.to_i }
    }
  end

  # Crops expected to be ready to pick in this week
  def milestones(dates)
    harvests.select { |planting| dates.cover?(planting.expected_harvest_on) }
            .map { |planting| { date: planting.expected_harvest_on, planting: planting } }
  end

  def harvests
    @harvests ||= Planting.where(plan: @plans, expected_harvest_on: @from..).where.not(stage: "done")
                          .includes(:crop, plan: :space).order(:expected_harvest_on, :id).to_a
  end

  def tasks
    @tasks ||= Task.where(plan: @plans, due_on: @from..(@from + MONTHS_AHEAD.months)).where.not(status: "skipped")
                   .includes(:guide_steps, planting: :crop, plan: :space).order(:due_on, :created_at).to_a
  end
end
