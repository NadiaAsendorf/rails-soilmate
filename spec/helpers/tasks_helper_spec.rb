require "rails_helper"

RSpec.describe TasksHelper, type: :helper do
  before { helper.extend(ScreensHelper) } # planting_name
  describe "#task_kind" do
    it "gives each kind of task an icon and a label" do
      expect(helper.task_kind(build(:task, kind: "watering"))).to eq([:droplet, "Watering"])
      expect(helper.task_kind(build(:task, kind: "maintenance"))).to eq([:scissors, "Maintenance"])
      expect(helper.task_kind(build(:task, kind: "weather_alert"))).to eq([:cloud, "Weather"])
      expect(helper.task_kind(build(:task, kind: "care"))).to eq([:sprout, "Care"])
    end

    # Everything the shared task card needs, so Today and the crop page show tasks the same way
    it "builds the task card's locals from a task" do
      planting = create(:planting, crop: create(:crop, name: "Basil"), variety: nil)
      task = create(:task, plan: planting.plan, planting: planting, kind: "watering", title: "Water it")

      locals = helper.task_card_locals(task)

      expect(locals).to include(title: "Water it", kind: "watering", kind_icon: :droplet, kind_label: "Watering",
                                tag: "Basil", tag_path: planting_path(planting), toggle_url: task_path(task),
                                toggle_params: { "task[status]" => "done" }, steps: [])
    end

    it "has an icon for every kind" do
      Task.kinds.each_key do |kind|
        icon, = helper.task_kind(build(:task, kind: kind))
        expect(helper.sm_icon(icon)).to include("<svg")
      end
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

    it "has no summary for a day without tasks" do
      expect(helper.week_day_locals({ date: date, tasks: [] })[:summary]).to be_nil
    end
  end

  it "adds a Skip button to a missed task's row" do
    task = create(:task, due_on: Date.yesterday)

    expect(helper.task_row_locals(task, skippable: true)[:skip_params]).to eq({ "task[status]" => "skipped" })
    expect(helper.task_row_locals(task, show_day: false)[:meta]).not_to include("Yesterday")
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

      expect(locals).to include(task_count: "3 tasks", summary: "3 tasks · 12 min")
      expect(locals[:milestones].size).to eq(1)
    end

    it "has no task count for a week without tasks" do
      expect(helper.calendar_week_locals(week(Date.new(2026, 12, 7)), today: today))
        .to include(task_count: nil, summary: nil)
    end
  end
end
