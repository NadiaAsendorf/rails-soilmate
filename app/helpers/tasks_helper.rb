# How tasks look on their cards (Today and the crop page): badge, kind icon, guide steps.
module TasksHelper
  # Icon and label for the kind of task, shown on its card: [:droplet, "Watering"]
  TASK_KINDS = {
    "watering" => [:droplet, "Watering"], "maintenance" => [:scissors, "Maintenance"],
    "weather_alert" => [:cloud, "Weather"], "care" => [:sprout, "Care"]
  }.freeze

  # Task badge: "Important" (amber) or the time of day ("Evening")
  def task_badge(task)
    return ["Weather alert", :warn] if task.weather_alert?
    return ["Important", :warn] if task.important?
    return [task.time_of_day.humanize, nil] if task.time_of_day.present? && !task.anytime?

    [nil, nil]
  end

  def task_kind(task)
    TASK_KINDS.fetch(task.kind, TASK_KINDS["care"])
  end

  # Everything components/task_card needs for one task, so Today and the crop page
  # show tasks the same way: render "components/task_card", **task_card_locals(task)
  def task_card_locals(task)
    badge, badge_variant = task_badge(task)
    kind_icon, kind_label = task_kind(task)
    {
      title: task.title, description: task.description, minutes: task.duration_min, done: task.done?,
      badge: badge, badge_variant: badge_variant, kind: task.kind, kind_icon: kind_icon, kind_label: kind_label,
      tag: (planting_name(task.planting) if task.planting), tag_path: (planting_path(task.planting) if task.planting),
      toggle_url: task_path(task), toggle_params: { "task[status]" => (task.done? ? "pending" : "done") },
      steps: task_steps(task), photo: (crop_photo(task.planting.crop) if task.planting)
    }
  end

  # Locals for components/task_row (compact lists): "Today · 5 min", plus the space when asked.
  # show_day: false when the list is already grouped by day; skippable: adds a "Skip" button.
  def task_row_locals(task, show_space: false, show_day: true, skippable: false)
    meta = [(relative_day(task.due_on) if show_day), (pluralize(task.duration_min, "min") if task.duration_min),
            (task.plan.space.name if show_space)].compact.join(" · ")
    task_card_locals(task).slice(:title, :description, :done, :kind, :kind_icon, :kind_label, :steps,
                                 :toggle_url, :toggle_params)
                          .merge(meta: meta, skip_params: ({ "task[status]" => "skipped" } if skippable))
  end

  # Locals for components/day (one day of Today's week ahead): { date:, tasks: } from TodayOverview
  def week_day_locals(day)
    tasks = day[:tasks]
    minutes = tasks.sum { |task| task.duration_min.to_i }
    summary = [pluralize(tasks.size, "task"), ("#{minutes} min" if minutes.positive?)].compact.join(" · ")
    {
      weekday: day[:date].strftime("%a"), day_number: day[:date].day,
      title: day_title(day[:date]),
      kinds: tasks.map(&:kind).uniq.map { |kind| [kind, *TASK_KINDS.fetch(kind)] },
      summary: (summary if tasks.any?)
    }
  end

  # A task's guide steps as plain values for components/task_card (already in position order)
  def task_steps(task)
    task.guide_steps.map do |step|
      { title: step.title, body: step.body, callout: step.callout_text, warning: step.warning? }
    end
  end

  # Locals for one week of the calendar (from TaskCalendar): the chip (components/week_chip:
  # title + task count) and the panel (components/week: dates, summary, ready crops)
  def calendar_week_locals(week, today: Date.today)
    {
      title: week_title(week[:starts_on], week[:ends_on], today), dates: week_dates(week[:starts_on], week[:ends_on]),
      task_count: (pluralize(week[:task_count], "task") if week[:task_count].positive?),
      summary: (week_summary(week) if week[:task_count].positive?),
      milestones: week[:milestones].map { |milestone| calendar_milestone(milestone) }
    }
  end

  private

  # "Today", "Tomorrow", else the weekday ("Friday"), never a date: the tile shows it
  def day_title(date)
    return "Today" if date == Date.today
    return "Tomorrow" if date == Date.tomorrow

    date.strftime("%A")
  end

  # "This week", "Next week", then the dates, short enough for a chip ("21–27 Dec", "28 Dec–3 Jan")
  def week_title(monday, sunday, today)
    weeks_away = (monday - today.beginning_of_week(:monday)).to_i / 7
    return "This week" if weeks_away <= 0
    return "Next week" if weeks_away == 1
    return "#{monday.day}–#{sunday.strftime('%-d %b')}" if monday.month == sunday.month

    "#{monday.strftime('%-d %b')}–#{sunday.strftime('%-d %b')}"
  end

  # "30 Nov – 6 Dec"
  def week_dates(monday, sunday)
    "#{monday.strftime('%-d %b')} – #{sunday.strftime('%-d %b')}"
  end

  def week_summary(week)
    [pluralize(week[:task_count], "task"), ("#{week[:minutes]} min" if week[:minutes].positive?)].compact.join(" · ")
  end

  # A crop expected to be ready that week, linking to its page
  def calendar_milestone(milestone)
    planting = milestone[:planting]
    {
      title: "#{planting_name(planting)} ready to pick", meta: "≈ #{milestone[:date].strftime('%a %-d %b')}",
      path: planting_path(planting), photo: crop_photo(planting.crop), space: planting.plan.space.name
    }
  end
end
