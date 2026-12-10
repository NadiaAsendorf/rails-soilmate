# How tasks look on their cards (Today and the crop page): badge, kind icon, guide steps.
module TasksHelper
  # Icon and label for the kind of task, shown on its card: [:droplet, "Watering"]
  TASK_KINDS = {
    "watering" => [:droplet, "Watering"], "maintenance" => [:wrench, "Maintenance"],
    "weather_alert" => [:cloud, "Weather"], "care" => [:sprout, "Care"],
    "harvest" => [:scissors, "Harvest"] # not a Task kind: picking tasks (Task#harvest?), orange
  }.freeze

  # Task badge: "Important" or "Weather alert" (amber). No time of day: it crowded the cards.
  # The form options for a "done" tick or button: ticking a task still to do plays a little
  # celebration before the page reloads (task_done_controller.js); undoing one doesn't.
  #   button_to url, ..., form: task_done_form(done)
  def task_done_form(done)
    return {} if done

    { data: { controller: "task-done", action: "submit->task-done#celebrate" } }
  end

  def task_badge(task)
    return ["Weather alert", :warn] if task.weather_alert?
    return ["Important", :warn] if task.important?

    [nil, nil]
  end

  # Which colour and icon a task gets: its kind, or "harvest" for picking tasks (orange scissors)
  def task_kind_key(task)
    task.harvest? ? "harvest" : task.kind
  end

  def task_kind(task)
    TASK_KINDS.fetch(task_kind_key(task), TASK_KINDS["care"])
  end

  # Everything components/task_card needs for one task, so Today and the crop page
  # show tasks the same way: render "components/task_card", **task_card_locals(task)
  def task_card_locals(task)
    badge, badge_variant = task_badge(task)
    kind_icon, kind_label = task_kind(task)
    {
      title: task.title, description: task.description, minutes: task.duration_min, done: task.done?,
      badge: badge, badge_variant: badge_variant,
      kind: task_kind_key(task), kind_icon: kind_icon, kind_label: kind_label,
      tag: (planting_name(task.planting) if task.planting), tag_path: (planting_path(task.planting) if task.planting),
      toggle_url: task_path(task), toggle_params: { "task[status]" => (task.done? ? "pending" : "done") },
      steps: task_steps(task), photo: (crop_photo(task.planting.crop) if task.planting)
    }
  end

  # Locals for components/task_row (compact lists): "Today · 5 min", plus the space when asked.
  # show_day: false when the list is already grouped by day.
  def task_row_locals(task, show_space: false, show_day: true)
    meta = [(relative_day(task.due_on) if show_day), (pluralize(task.duration_min, "min") if task.duration_min),
            (task.plan.space.name if show_space)].compact.join(" · ")
    task_card_locals(task).slice(:title, :description, :done, :kind, :kind_icon, :kind_label, :steps,
                                 :toggle_url, :toggle_params)
                          .merge(meta: meta)
  end

  # Today's Missed rows: the crop's photo instead of the kind icon, its name as a tag, and "open=missed"
  # sent with the tick so the fold stays open after the page reloads (TasksController#update). Ticking is the
  # only action.
  def missed_row_locals(task, show_space: false)
    locals = task_row_locals(task, show_space: show_space)
    card = task_card_locals(task)
    locals.merge(photo: card[:photo], tag: card[:tag],
                 toggle_params: locals[:toggle_params].to_h.merge("open" => "missed"))
  end

  # Locals for components/day (one day of the calendar): { date:, tasks:, ready: } from TaskCalendar.
  # A crop ready to pick that day adds the orange scissors (named in its tooltip) and "Kale harvest-ready".
  def week_day_locals(day)
    tasks = day[:tasks]
    ready = Array(day[:ready])
    ready_text = ("#{ready.map { |planting| planting_name(planting) }.to_sentence} harvest-ready" if ready.any?)
    {
      weekday: day[:date].strftime("%a"), day_number: day[:date].day,
      title: day_title(day[:date]),
      kinds: day_kinds(tasks, ready_text),
      summary: [day_task_summary(tasks), ready_text].compact.join(" · ").presence
    }
  end

  # A task's guide steps as plain values for components/task_card (already in position order)
  def task_steps(task)
    task.guide_steps.map do |step|
      { title: step.title, body: step.body, callout: step.callout_text, warning: step.warning? }
    end
  end

  # Locals for one week of the calendar (from TaskCalendar): the chip (components/week_chip:
  # title + task count, harvest: the orange dot) and the panel (components/week: dates, summary)
  def calendar_week_locals(week, today: Date.today)
    {
      title: week_title(week[:starts_on], week[:ends_on], today), dates: week_dates(week[:starts_on], week[:ends_on]),
      task_count: (pluralize(week[:task_count], "task") if week[:task_count].positive?),
      summary: (week_summary(week) if week[:task_count].positive?),
      harvest: week[:milestones].any?
    }
  end

  private

  # One icon per kind of task that day; the harvest scissors once, named after the ready crops when there are some
  def day_kinds(tasks, ready_text)
    kinds = tasks.map { |task| task_kind_key(task) }.uniq.map { |kind| [kind, *TASK_KINDS.fetch(kind)] }
    return kinds unless ready_text

    kinds.reject { |kind, *| kind == "harvest" } + [["harvest", :scissors, ready_text]]
  end

  # "2 tasks · 15 min", or nil without tasks
  def day_task_summary(tasks)
    return nil if tasks.empty?

    minutes = tasks.sum { |task| task.duration_min.to_i }
    [pluralize(tasks.size, "task"), ("#{minutes} min" if minutes.positive?)].compact.join(" · ")
  end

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
end
