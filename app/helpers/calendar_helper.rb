# The calendar on Today (shared/_calendar): its weeks grouped by month (a tab per month, then that month's week
# chips), and the locals for each week (components/week_chip, components/week) and day (components/day).
module CalendarHelper
  # [{ name: "December", weeks: [[week, chip_locals], ...] }, ...] from TaskCalendar's result.
  # A week belongs to the month it ends in (28 Dec–3 Jan is in January).
  # Only weeks with something in them, or still inside the planned care (`planned_until`): care is planned three
  # weeks ahead, so later weeks would only say "nothing yet"; a month without such weeks isn't shown.
  def calendar_months(calendar, today: Date.today)
    weeks = calendar[:weeks].select { |week| calendar_week_shown?(week, calendar[:planned_until]) }
    weeks.group_by { |week| week[:ends_on].beginning_of_month }.map do |first_day, month_weeks|
      chips = month_weeks.map { |week| [week, calendar_week_locals(week, today: today)] }
      { name: first_day.strftime("%B"), weeks: chips }
    end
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

  def calendar_week_shown?(week, planned_until)
    week[:task_count].positive? || week[:milestones].any? || (planned_until && week[:starts_on] <= planned_until)
  end

  # One icon per kind of task that day; the harvest scissors once, named after the ready crops when there are some
  def day_kinds(tasks, ready_text)
    kinds = tasks.map { |task| task_kind_key(task) }.uniq.map { |kind| [kind, *TasksHelper::TASK_KINDS.fetch(kind)] }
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
