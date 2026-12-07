# Away mode: when the gardener sets travel dates (Profile), every active plan gets a task to get the
# plants ready the day before leaving (its steps are TripPrep's tips) and a check the day after
# coming back. Changing or clearing the dates moves or removes them (finished ones are kept).
# Tasks during the trip are paused: they never count as missed (TodayOverview).
#
#   AwayTasks.new(user).call
class AwayTasks
  include CareTaskHelpers

  BEFORE_TITLE = "Get your plants ready for your trip".freeze
  BACK_TITLE = "Welcome back: check on your plants".freeze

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

  # The day before leaving, or today if the trip starts today
  def before_task
    task_for(nil, BEFORE_TITLE, [@user.away_from - 1, @today].max,
             "A few things before you go, so your plants are fine while you're away.",
             kind: "maintenance", priority: "important", time_of_day: "evening", duration_min: 20,
             steps: before_steps)
  end

  # What to prepare for these plants and this trip (TripPrep): the basics, tricks or a plant sitter
  def before_steps
    @before_steps ||= TripPrep.new(@user).call[:tips].map { |tip| step(tip[:title], tip[:text]) }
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
