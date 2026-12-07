require "rails_helper"

# Away mode, set on the Profile page
RSpec.describe "Trips", type: :request do
  let(:user) { create(:user) }
  let!(:plan) { create(:plan, space: create(:space, user: user), status: "active") }

  before { sign_in user }

  it "asks on the Profile page when I'm going away" do
    get profile_path

    expect(response.body).to include("Going away?", "user[away_from]", "user[away_until]", trip_path)
  end

  it "saves the trip and adds the get-ready and welcome-back tasks" do
    patch trip_path, params: { user: { away_from: Date.today + 5, away_until: Date.today + 12 } }

    expect(user.reload.away_dates).to eq((Date.today + 5)..(Date.today + 12))
    expect(plan.tasks.pluck(:title)).to include(AwayTasks::BEFORE_TITLE, AwayTasks::BACK_TITLE)
    expect(response).to redirect_to(profile_path)
    expect(flash[:notice]).to include("Have a good trip")
  end

  it "says what's wrong with the dates" do
    patch trip_path, params: { user: { away_from: Date.today + 5, away_until: Date.today + 1 } }

    expect(user.reload.away_dates).to be_nil
    expect(flash[:alert]).to include("on or after the day you leave")
  end

  # What to prepare, for these plants and this trip: a verdict, each crop, then the tips
  it "summarises on the Profile page what to prepare for the plants" do
    plan = create(:plan, space: create(:space, user: user), status: "active")
    create(:planting, plan: plan, crop: create(:crop, name: "Cherry Tomato", dry_days: 2), stage: "growing")
    user.update!(away_from: Date.today + 5, away_until: Date.today + 34) # a month: too long in any season

    get profile_path

    prep = response.body[%r{Before you go</h2>.*?</section>}m]
    expect(prep).to include("Ask someone to water while you", "Cherry Tomato", "Needs watering",
                            "Water bottle drip", "Ask someone to water")
  end

  it "shows the trip on the Profile page, with I'm back to end it" do
    user.update!(away_from: Date.today, away_until: Date.today + 3)

    get profile_path

    expect(response.body).to include("I'm back", trip_path)
  end

  it "ends the trip and removes its tasks with I'm back" do
    patch trip_path, params: { user: { away_from: Date.today + 5, away_until: Date.today + 12 } }

    delete trip_path

    expect(user.reload.away_dates).to be_nil
    expect(plan.tasks.where(title: [AwayTasks::BEFORE_TITLE, AwayTasks::BACK_TITLE])).to be_empty
  end

  # While away, Today pauses the tasks and wishes a good trip
  it "shows Enjoy your trip on Today instead of the tasks" do
    create(:task, plan: plan, due_on: Date.today, title: "Water the basil")
    user.update!(away_from: Date.today - 1, away_until: Date.today + 3)

    get root_path

    expect(response.body).to include("Enjoy your trip", "Back on")
    expect(response.body).not_to include("Water the basil")
  end
end
