require "rails_helper"

RSpec.describe AwayTasks do
  let(:today) { Date.new(2027, 6, 20) }
  let(:user) { create(:user) }
  let!(:plan) { create(:plan, space: create(:space, user: user), status: "active") }

  def plan_trip(from, back)
    user.update!(away_from: from, away_until: back)
    described_class.new(user, today: today).call
  end

  it "adds a task to get ready the day before leaving and a check the day after coming back" do
    plan_trip(Date.new(2027, 7, 1), Date.new(2027, 7, 5))

    ready = plan.tasks.find_by(title: AwayTasks::BEFORE_TITLE)
    back = plan.tasks.find_by(title: AwayTasks::BACK_TITLE)
    expect(ready).to have_attributes(due_on: Date.new(2027, 6, 30), kind: "maintenance", priority: "important")
    expect(ready.guide_steps.pluck(:title)).to include("Water deeply", "Pick what's ripe")
    expect(back.due_on).to eq(Date.new(2027, 7, 6))
    expect(back.guide_steps).not_to be_empty
  end

  # The steps are TripPrep's tips for these plants and this trip
  it "asks to find a plant sitter when the plants won't last the trip" do
    create(:planting, plan: plan, crop: create(:crop, dry_days: 2), stage: "growing")

    plan_trip(Date.new(2027, 7, 1), Date.new(2027, 7, 20))

    steps = plan.tasks.find_by(title: AwayTasks::BEFORE_TITLE).guide_steps.pluck(:title)
    expect(steps).to include("Water deeply", "Ask someone to water", "Drip watering kit")
  end

  it "gets ready today when the trip starts today" do
    plan_trip(today, today + 3)

    expect(plan.tasks.find_by(title: AwayTasks::BEFORE_TITLE).due_on).to eq(today)
  end

  it "moves the tasks when the dates change, and removes them when the trip is cancelled" do
    plan_trip(Date.new(2027, 7, 1), Date.new(2027, 7, 5))
    plan_trip(Date.new(2027, 8, 1), Date.new(2027, 8, 5))

    expect(plan.tasks.where(title: AwayTasks::BEFORE_TITLE).pluck(:due_on)).to eq([Date.new(2027, 7, 31)])

    plan_trip(nil, nil)
    expect(plan.tasks.where(title: [AwayTasks::BEFORE_TITLE, AwayTasks::BACK_TITLE])).to be_empty
  end

  it "keeps a finished away task" do
    plan_trip(Date.new(2027, 7, 1), Date.new(2027, 7, 5))
    plan.tasks.find_by(title: AwayTasks::BEFORE_TITLE).done!

    plan_trip(nil, nil)

    expect(plan.tasks.where(title: AwayTasks::BEFORE_TITLE).count).to eq(1)
  end
end
