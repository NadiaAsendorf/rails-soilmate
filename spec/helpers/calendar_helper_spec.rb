require "rails_helper"

RSpec.describe CalendarHelper, type: :helper do
  def week(monday, task_count: 0, milestones: [])
    { starts_on: monday, ends_on: monday + 6, days: [], task_count: task_count, minutes: 0, milestones: milestones }
  end

  describe "#calendar_months" do
    let(:today) { Date.new(2026, 12, 10) }
    let(:weeks) { [Date.new(2026, 12, 7), Date.new(2026, 12, 28), Date.new(2027, 1, 4)].map { |monday| week(monday) } }

    # A week belongs to the month it ends in, so 28 Dec–3 Jan is January's first week
    it "groups the weeks under the month they end in" do
      months = helper.calendar_months({ weeks: weeks, planned_until: Date.new(2027, 1, 10) }, today: today)

      expect(months.map { |month| month[:name] }).to eq(%w[December January])
      expect(months.last[:weeks].map { |week, _locals| week[:starts_on] })
        .to eq([Date.new(2026, 12, 28), Date.new(2027, 1, 4)])
    end

    # Care is planned three weeks ahead: the weeks after it with nothing in them (and months left empty) aren't
    # shown. A week with a crop ready to pick stays, however far ahead.
    it "leaves out the weeks after the planned care that have nothing in them, and empty months" do
      weeks = [week(Date.new(2026, 12, 7), task_count: 3), week(Date.new(2026, 12, 14)),
               week(Date.new(2026, 12, 28)), week(Date.new(2027, 1, 4)), week(Date.new(2027, 2, 1)),
               week(Date.new(2027, 3, 1), milestones: [{ crop: "Kale" }])]

      months = helper.calendar_months({ weeks: weeks, planned_until: Date.new(2026, 12, 20) }, today: today)

      expect(months.map { |month| month[:name] }).to eq(%w[December March])
      expect(months.first[:weeks].map { |week, _locals| week[:starts_on] })
        .to eq([Date.new(2026, 12, 7), Date.new(2026, 12, 14)]) # 14–20 Dec is still planned, even if empty
    end

    it "gives each week its chip's locals (title and count)" do
      months = helper.calendar_months({ weeks: [week(Date.new(2026, 12, 7), task_count: 3)],
                                        planned_until: Date.new(2026, 12, 13) }, today: today)

      _week, locals = months.first[:weeks].first
      expect(locals).to include(title: "This week", task_count: "3 tasks")
    end
  end

  # One day of Today's week ahead (components/day)
  describe "#week_day_locals" do
    let(:date) { Date.today + 2 }

    it "sums up a day's tasks with their kinds and minutes" do
      tasks = [build(:task, kind: "watering", duration_min: 5), build(:task, kind: "watering", duration_min: 10),
               build(:task, kind: "care", duration_min: nil)]

      locals = helper.week_day_locals({ date: date, tasks: tasks })

      expect(locals).to include(weekday: date.strftime("%a"), day_number: date.day, title: date.strftime("%A"),
                                summary: "3 tasks · 15 min")
      expect(locals[:kinds]).to eq([["watering", :droplet, "Watering"], ["care", :sprout, "Care"]])
    end

    it "calls today and tomorrow by name (My Space's calendar starts today)" do
      expect(helper.week_day_locals({ date: Date.today, tasks: [] })[:title]).to eq("Today")
      expect(helper.week_day_locals({ date: Date.tomorrow, tasks: [] })[:title]).to eq("Tomorrow")
    end

    # A week ahead reads as weekdays, never "10 Dec"
    it "names the day a week from now by its weekday" do
      in_a_week = Date.today + 7

      expect(helper.week_day_locals({ date: in_a_week, tasks: [] })[:title]).to eq(in_a_week.strftime("%A"))
    end

    it "adds a orange scissors for a crop ready to pick that day" do
      planting = create(:planting, crop: create(:crop, name: "Kale"), variety: nil)

      locals = helper.week_day_locals({ date: date, tasks: [], ready: [planting] })

      expect(locals[:kinds]).to eq([["harvest", :scissors, "Kale harvest-ready"]])
      expect(locals[:summary]).to eq("Kale harvest-ready")
    end

    it "has no summary for a day without tasks" do
      expect(helper.week_day_locals({ date: date, tasks: [] })[:summary]).to be_nil
    end
  end

  # One week of the calendar: a chip in the week strip, and its panel with the days
  describe "#calendar_week_locals" do
    let(:today) { Date.new(2026, 12, 3) } # Thursday

    def week(monday, task_count: 0, minutes: 0, milestones: [])
      { starts_on: monday, ends_on: monday + 6, days: [], milestones: milestones,
        task_count: task_count, minutes: minutes }
    end

    it "calls the first two weeks by name, later ones by their dates" do
      titles = [Date.new(2026, 11, 30), Date.new(2026, 12, 7), Date.new(2026, 12, 21), Date.new(2026, 12, 28)]
               .map { |monday| helper.calendar_week_locals(week(monday), today: today)[:title] }

      expect(titles).to eq(["This week", "Next week", "21–27 Dec", "28 Dec–3 Jan"])
    end

    it "gives the full dates for the panel" do
      expect(helper.calendar_week_locals(week(Date.new(2026, 11, 30)), today: today))
        .to include(dates: "30 Nov – 6 Dec")
    end

    it "counts the tasks for the chip and sums them up for the panel" do
      planting = create(:planting)
      locals = helper.calendar_week_locals(
        week(Date.new(2026, 12, 7), task_count: 3, minutes: 12,
                                    milestones: [{ date: Date.new(2026, 12, 9), planting: planting }]), today: today
      )

      expect(locals).to include(task_count: "3 tasks", summary: "3 tasks · 12 min", harvest: true)
    end

    it "has no task count for a week without tasks" do
      expect(helper.calendar_week_locals(week(Date.new(2026, 12, 7)), today: today))
        .to include(task_count: nil, summary: nil)
    end
  end
end
