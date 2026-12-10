# The calendar on Today (shared/_calendar): its weeks grouped by month, so the card shows a tab per month and
# only that month's week chips, instead of one long strip of 13 weeks.
module CalendarHelper
  # [{ name: "December", weeks: [[week, chip_locals], ...] }, ...] from TaskCalendar's result.
  # A week belongs to the month it ends in (28 Dec–3 Jan is in January).
  def calendar_months(calendar, today: Date.today)
    calendar[:weeks].group_by { |week| week[:ends_on].beginning_of_month }.map do |first_day, weeks|
      { name: first_day.strftime("%B"), weeks: weeks.map { |week| [week, calendar_week_locals(week, today: today)] } }
    end
  end
end
