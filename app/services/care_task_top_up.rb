# Care is planned three weeks at a time (CareTaskPlanner). This keeps it going: when less than a
# week of tasks is left, it plans the next three weeks, starting the day after the last task
# (or today, if the last task is in the past). Run every day by CareTaskTopUpJob.
#
#   CareTaskTopUp.new(plan).call
class CareTaskTopUp
  LOOKAHEAD_DAYS = 7

  def initialize(plan, today: Date.today, use_ai: true)
    @plan = plan
    @today = today
    @use_ai = use_ai
  end

  def call
    last_day = @plan.tasks.where.not(kind: "weather_alert").maximum(:due_on)
    return if last_day && last_day >= @today + LOOKAHEAD_DAYS

    start = [last_day ? last_day + 1 : @today, @today].max
    # Only care: buying and sowing belong to the plan's first day (or a crop added by Change my plan)
    CareTaskPlanner.new(@plan, today: start, use_ai: @use_ai).care
  end
end
