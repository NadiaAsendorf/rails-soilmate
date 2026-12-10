require "rails_helper"

RSpec.describe CalendarHelper, type: :helper do
  def week(monday, task_count: 0)
    { starts_on: monday, ends_on: monday + 6, days: [], task_count: task_count, minutes: 0, milestones: [] }
  end

  describe "#calendar_months" do
    let(:today) { Date.new(2026, 12, 10) }
    let(:weeks) { [Date.new(2026, 12, 7), Date.new(2026, 12, 28), Date.new(2027, 1, 4)].map { |monday| week(monday) } }

    # A week belongs to the month it ends in, so 28 Dec–3 Jan is January's first week
    it "groups the weeks under the month they end in" do
      months = helper.calendar_months({ weeks: weeks }, today: today)

      expect(months.map { |month| month[:name] }).to eq(%w[December January])
      expect(months.last[:weeks].map { |week, _locals| week[:starts_on] })
        .to eq([Date.new(2026, 12, 28), Date.new(2027, 1, 4)])
    end

    it "gives each week its chip's locals (title and count)" do
      months = helper.calendar_months({ weeks: [week(Date.new(2026, 12, 7), task_count: 3)] }, today: today)

      _week, locals = months.first[:weeks].first
      expect(locals).to include(title: "This week", task_count: "3 tasks")
    end
  end
end
