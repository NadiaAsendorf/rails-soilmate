# The user's notifications, built from data we already have (no notifications table):
# weather alerts, missed tasks, crops ready to pick, today's tasks and the week's harvest.
# Admins also hear about the crops the AI added that wait for their review.
#
#   NotificationFeed.new(current_user.plans.active).call
#   # => [{ kind: :weather_alert, task: <Task>, urgent: true, at: <Time> },
#   #     { kind: :missed_tasks, count: 2, urgent: true, at: <Time> },
#   #     { kind: :ready_to_harvest, planting: <Planting>, urgent: true, at: <Time> },
#   #     { kind: :todays_tasks, count: 3, minutes: 15, urgent: false, at: <Time> },
#   #     { kind: :weekly_harvest, weight_g: 640, co2_saved_g: 900, urgent: false, at: <Time> }]
#
#   NotificationFeed.new(plans, admin: true).call # admins also get:
#   # => [{ kind: :crops_to_review, names: ["Malabar Spinach"], urgent: true, at: <Time> }, ...]
#
# Urgent ones come first. :at is when the notification appeared: the bell counts the
# ones that appeared after the user last opened the page (new_count).
# The texts and links are in the view (notifications/_notification.html.erb).
class NotificationFeed
  WEEK_DAYS = 7 # the weekly summary covers today and the 6 days before

  # away: the gardener's trip (User#away_dates): no missed tasks from it, no "today's tasks" during it
  # admin: true adds the crops waiting for review (User#admin?)
  def initialize(plans, today: Date.today, away: nil, admin: false)
    @plans = Array(plans)
    @today = today
    @away = away
    @admin = admin
  end

  def call
    crops_to_review + garden_notifications
  end

  # How many notifications appeared after seen_at (when the user last opened the page).
  # Every notification counts when they never opened it (seen_at is nil). Shown on the bell.
  def new_count(seen_at)
    notifications = call
    return notifications.size if seen_at.nil?

    notifications.count { |notification| notification[:at] > seen_at }
  end

  private

  # Everything about the gardener's own plans
  def garden_notifications
    return [] if @plans.empty?

    # Same numbers as the Today screen: today's tasks, missed tasks and crops ready to pick
    today = TodayOverview.new(@plans, today: @today, away: @away).call

    weather_alerts + missed_tasks(today) + ready_to_harvest(today) + todays_tasks(today) + weekly_harvest
  end

  # Admins: one notification for all the crops the AI added that wait for review.
  # New when the latest of them was added.
  def crops_to_review
    return [] unless @admin

    crops = Crop.pending.order(:created_at).to_a
    return [] if crops.empty?

    [{ kind: :crops_to_review, names: crops.map(&:name), urgent: true, at: crops.last.created_at }]
  end

  # One notification per weather alert still to deal with (today or later). New when the alert was created.
  def weather_alerts
    Task.where(plan: @plans, due_on: @today..).weather_alert.pending.order(:due_on).map do |task|
      { kind: :weather_alert, task: task, urgent: true, at: task.created_at }
    end
  end

  # One notification for all the tasks left over from the last days.
  # New when the latest of them became missed: the morning after its day.
  def missed_tasks(today)
    tasks = today[:missed_tasks]
    return [] if tasks.empty?

    [{ kind: :missed_tasks, count: tasks.size, urgent: true, at: (tasks.map(&:due_on).max + 1).beginning_of_day }]
  end

  # One notification per crop that is ready to pick
  def ready_to_harvest(today)
    today[:ready_plantings].map do |planting|
      { kind: :ready_to_harvest, planting: planting, urgent: true, at: ready_since(planting) }
    end
  end

  # When a crop became ready: its expected harvest day, or when it was marked "harvesting" earlier than that
  def ready_since(planting)
    expected = planting.expected_harvest_on
    return expected.beginning_of_day if expected && expected <= @today

    planting.updated_at
  end

  # One notification with today's tasks still to do (weather alerts have their own). New every day.
  def todays_tasks(today)
    tasks = today[:tasks].select { |task| task.pending? && !task.weather_alert? }
    return [] if tasks.empty? || @away&.cover?(@today) # away: today's tasks are paused

    [{ kind: :todays_tasks, count: tasks.size, minutes: tasks.sum { |task| task.duration_min.to_i },
       urgent: false, at: @today.beginning_of_day }]
  end

  # What was harvested in the last 7 days and how much CO2 it saved. New when a harvest is logged.
  def weekly_harvest
    harvests = Harvest.for_plans(@plans.map(&:id))
                      .where(harvested_on: (@today - (WEEK_DAYS - 1))..@today)
                      .includes(planting: :crop)
    return [] if harvests.empty?

    [{ kind: :weekly_harvest, weight_g: harvests.sum(&:weight_g), co2_saved_g: harvests.sum(&:co2_saved_g),
       urgent: false, at: harvests.map(&:created_at).max }]
  end
end
