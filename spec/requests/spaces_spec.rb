require "rails_helper"

RSpec.describe "My Space", type: :request do
  let(:user) { create(:user) }
  let(:space) { create(:space, user: user, sun_hours_per_day: 6.5) }
  let(:plan) { create(:plan, space: space) }

  before { sign_in user }

  it "opens each crop's own page from its card, with a coloured stage" do
    planting = create(:planting, plan: plan, crop: create(:crop, name: "Basil"), stage: "harvesting")

    get space_path(space)

    expect(response.body).to include(planting_path(planting), "Ready to pick", "sm-pill--pop")
  end

  it "uses its own banner photo" do
    get space_path(space)

    banner = %r{<img (?=[^>]*class="sm-hero__photo")(?=[^>]*src="/assets/my-space-[0-9a-f]+\.jpg")}
    expect(response.body).to match(banner)
  end

  it "shows the sun hours in the page instead of in the photo banner" do
    get space_path(space)

    expect(response.body).to include("6.5 h sun")
    expect(response.body).not_to include("sm-ring")
  end

  it "offers Log harvest right on the card of a crop that is ready to pick" do
    ready = create(:planting, plan: plan, crop: create(:crop, name: "Basil"), stage: "harvesting")
    growing = create(:planting, plan: plan, crop: create(:crop, name: "Kale"), stage: "growing")

    get space_path(space)

    ready_button = /<a (?=[^>]*sm-btn--pop)(?=[^>]*href="#{Regexp.escape(new_harvest_path(planting_id: ready.id))}")/
    expect(response.body).to match(ready_button)
    expect(response.body).not_to include(new_harvest_path(planting_id: growing.id))
  end

  it "no longer shows the weekly dedication or the planter layout (those live elsewhere)" do
    get space_path(space)

    expect(response.body).not_to include("Weekly Dedication", "Modular planter layout")
  end

  it "shows the active plan here: summary, estimates, tasks and plan actions" do
    plan.update!(title: "Balcony herbs", summary: "Herbs for pasta.", estimated_harvest_g: 6000)
    create(:task, plan: plan, title: "Water the basil", due_on: Date.today)

    get space_path(space)

    expect(response.body).to include("Balcony herbs", "Herbs for pasta.", "≈ 6 kg", "How are these estimated?")
    expect(response.body).to include("Water the basil", edit_plan_path(plan), "New plan", new_space_plan_path(space))
  end

  it "invites me to make a plan when there is none" do
    get space_path(space)

    expect(response.body).to include("No plan yet", new_space_plan_path(space))
  end

  it "has Log harvest in lime next to New plan, at the top" do
    create(:planting, plan: plan)

    get space_path(space)

    header = response.body[%r{<div class="sm-screen-head">.*?</div>\s*<div class="sm-split">}m]
    expect(header).to include(new_harvest_path, "sm-btn--pop", "Log harvest", "New plan")
    expect(header.index("Log harvest")).to be < header.index("New plan")
  end

  it "has a button to check the weather now" do
    get space_path(space)

    expect(response.body).to include(%(action="#{space_weather_check_path(space)}"), "Check the weather now")
  end
end
