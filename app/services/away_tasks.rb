# Away mode: when the gardener sets travel dates (Profile), every active plan gets a task to get the
# plants ready the day before leaving, and a check the day after coming back. Changing or clearing
# the dates moves or removes them (finished ones are kept). Tasks during the trip are paused:
# they never count as missed (TodayOverview).
#
#   AwayTasks.new(user).call
class AwayTasks
  include CareTaskHelpers

  BEFORE_TITLE = "Get your plants ready for your trip".freeze
  BACK_TITLE = "Welcome back: check on your plants".freeze
  LONG_TRIP_DAYS = 7 # longer than this, one deep watering isn't enough

  def initialize(user, today: Date.today)
    @user = user
    @today = today
  end

  def call
    plans = @user.plans.active
    Task.where(plan: plans, title: [BEFORE_TITLE, BACK_TITLE]).pending.destroy_all
    return if @user.away_dates.nil?

    plans.each do |plan|
      [before_task, back_task].each { |attributes| save_task(plan, attributes) }
    end
  end

  private

  def trip_days
    (@user.away_until - @user.away_from).to_i + 1
  end

  # The day before leaving, or today if the trip starts today
  def before_task
    task_for(nil, BEFORE_TITLE, [@user.away_from - 1, @today].max,
             "A few things before you go, so your plants are fine while you're away.",
             kind: "maintenance", priority: "important", time_of_day: "evening", duration_min: 20,
             steps: before_steps)
  end

  def before_steps
    steps = [
      step("Water deeply", "Water every pot until it runs out of the bottom, the evening before you leave."),
      step("Move pots into the shade", "Group them together in a shady, sheltered corner: they dry out much slower.",
           tip: "Pots standing in a tray with a little water stay moist for days."),
      step("Pick what's ripe", "Harvest everything that's ready, or it will be over by the time you're back.")
    ]
    return steps if trip_days <= LONG_TRIP_DAYS

    steps << step("Ask someone to water", "Away #{trip_days} days: ask a neighbour or friend to water " \
                                          "once or twice a week, and show them where everything is.")
  end

  def back_task
    task_for(nil, BACK_TITLE, @user.away_until + 1, "See how your plants did while you were away.",
             kind: "maintenance", priority: "important", duration_min: 15, steps: [
               step("Water", "Check the soil with a finger and water anything that's dry, slowly and deeply."),
               step("Look for pests", "Check under the leaves for aphids, slugs or holes."),
               step("Pick what's ready", "Harvest what's ripe, then update each crop's stage on its page.")
             ])
  end

  def save_task(plan, attributes)
    steps = attributes.delete(:steps)
    task = plan.tasks.create!(attributes)
    steps.each_with_index { |step, index| task.guide_steps.create!(step.merge(position: index + 1)) }
  end
end
