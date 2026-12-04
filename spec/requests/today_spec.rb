require "rails_helper"

RSpec.describe "Today", type: :request do
  let(:user) { create(:user) }
  let(:plan) { create(:plan, space: create(:space, user: user)) }

  before { sign_in user }

  it "reminds me to log a harvest for crops that are ready to pick" do
    ready = create(:planting, plan: plan, crop: create(:crop, name: "Basil"), stage: "harvesting")
    create(:planting, plan: plan, crop: create(:crop, name: "Kale"), stage: "growing")

    get root_path

    expect(response.body).to include("Ready to pick", "Basil")
    harvest_link = Regexp.escape(new_harvest_path(planting_id: ready.id))
    expect(response.body).to match(/<a (?=[^>]*sm-btn--pop)(?=[^>]*href="#{harvest_link}")/)
  end

  it "doesn't show the reminder when nothing is ready" do
    create(:planting, plan: plan, stage: "growing")

    get root_path

    # (the calendar may still show its harvest date further ahead)
    expect(response.body).not_to include(%(<h2 class="sm-card__title">Ready to pick</h2>))
  end

  # The guide opens right in the task card (like "How are these estimated?"), no extra page needed
  it "shows each task's step-by-step guide in an expandable section" do
    task = create(:task, plan: plan, title: "Water the basil", due_on: Date.today)
    create(:guide_step, task: task, position: 2, title: "Water slowly at the base", body: "Until it drips out.")
    create(:guide_step, task: task, position: 1, title: "Feel the soil", body: "Push a finger in 2 cm.",
                        callout_kind: "tip", callout_text: "Morning is best")

    get root_path

    expect(response.body).to include("<details", "Step-by-step guide", "2 steps")
    expect(response.body.index("Feel the soil")).to be < response.body.index("Water slowly at the base")
    expect(response.body).to include("Push a finger in 2 cm.", "Morning is best")
  end

  it "has no guide section for a task without steps" do
    create(:task, plan: plan, title: "Water the basil", due_on: Date.today)

    get root_path

    expect(response.body).not_to include("Step-by-step guide")
  end

  # Missed tasks come first, in red, so they're not forgotten
  describe "missed tasks" do
    # Both are buttons on the right; Mark as done is the main action (lime), Skip the outlined one
    it "puts Skip and Mark as done on the right, with Mark as done as the main button" do
      create(:task, plan: plan, title: "Sow the radishes", due_on: Date.yesterday)

      get root_path

      actions = response.body[%r{<div class="sm-task-row__actions">.*?</div>}m]
      expect(actions).to match(/<button[^>]*class="sm-btn sm-btn--outline"[^>]*>\s*Skip/)
      expect(actions).to match(/<button[^>]*class="sm-btn sm-btn--pop"[^>]*>.*Mark as done/m)
      expect(actions.index("Skip")).to be < actions.index("Mark as done") # main action last, on the far right
    end

    it "lists them first, above today's tasks, with Done and Skip" do
      create(:task, plan: plan, title: "Water the basil", due_on: Date.today)
      missed = create(:task, plan: plan, title: "Sow the radishes", due_on: Date.yesterday)

      get root_path

      body = response.body
      expect(body).to include('id="missed"', "Missed", "Sow the radishes", "Mark as done", "Skip")
      expect(body.index('id="missed"')).to be < body.index("Today&#39;s Plant Care")
      expect(body.index('id="missed"')).to be < body.index("Water the basil")
      expect(body).not_to include("Catch up") # the red Missed card at the top is enough
      expect(body).to include(%(name="task[status]" value="skipped"))
      expect(body).to include(task_path(missed))
    end

    it "shows them in red, so it's clear they were missed" do
      create(:task, plan: plan, title: "Sow the radishes", due_on: Date.yesterday)

      get root_path

      missed = response.body[%r{<div id="missed".*?</h2>.*?</span>}m]
      expect(missed).to include("sm-card sm-card--danger", "sm-pill sm-pill--danger")
    end

    it "has no missed section when everything is done" do
      create(:task, plan: plan, due_on: Date.yesterday, status: "done")

      get root_path

      expect(response.body).not_to include('id="missed"')
    end
  end

  # The calendar: 3 months ahead, week by week, with each day's tasks and harvest dates
  describe "the calendar" do
    it "shows the next 3 months below today's tasks, week by week" do
      create(:task, plan: plan, title: "Water the basil", due_on: Date.today)
      create(:task, plan: plan, title: "Thin the radishes", due_on: Date.tomorrow, duration_min: 5)
      create(:task, plan: plan, title: "Feed the tomatoes", due_on: Date.today + 40)
      create(:planting, plan: plan, crop: create(:crop, name: "Kale"), variety: nil,
                        expected_harvest_on: Date.today + 60)

      get root_path

      body = response.body
      expect(body).to include("Calendar", "Next 3 months", "This week", "Tomorrow", "Thin the radishes")
      expect(body).to include("Feed the tomatoes", "Kale ready to pick", "sm-week-chip--harvest")
      expect(body.index("Water the basil")).to be < body.index("Calendar")
    end

    # Week chips on top: tap one to see that week's days (only the first is shown at first)
    it "has a chip per week, with only the current week's days shown" do
      create(:task, plan: plan, title: "Feed the tomatoes", due_on: Date.today + 40)

      get root_path

      body = response.body
      expect(body).to include('role="tablist"', 'aria-selected="true"', "Next week")
      later_panel = body[/<div [^>]*role="tabpanel"[^>]*hidden.*?Feed the tomatoes/m]
      expect(later_panel).to be_present
    end

    it "says until when the daily care is planned" do
      create(:task, plan: plan, due_on: Date.today + 20)

      get root_path

      expect(response.body).to include("Daily care is planned until #{(Date.today + 20).strftime('%-d %B')}")
    end
  end

  # The side card looks like Impact's: a donut, then icon rows
  it "shows today's progress as a donut with icon rows" do
    create(:task, plan: plan, due_on: Date.today, status: "done", duration_min: 5)
    create(:task, plan: plan, due_on: Date.today, duration_min: 10)
    plan.update!(estimated_harvest_g: 1400)

    get root_path

    body = response.body
    expect(body).to include("sm-donut", "50% of today&#39;s tasks done", "1 of 2 done")
    expect(body).to include("sm-facts", "Time left today", "10 min", "Projected harvest", "≈ 1.4 kg")
    expect(body).not_to include("sm-progress")
  end

  # An old frost warning nobody ticked shouldn't keep the bell lit forever
  it "doesn't light the bell for a weather alert from an earlier day" do
    create(:task, plan: plan, kind: "weather_alert", due_on: Date.yesterday)

    get root_path

    expect(response.body).not_to include("data-unread")
  end

  it "lights the bell for today's weather alert" do
    create(:task, plan: plan, kind: "weather_alert", due_on: Date.today)

    get root_path

    expect(response.body).to include("data-unread")
  end

  describe "with two spaces" do
    let(:rooftop) { create(:space, user: user, name: "Rooftop garden") }
    let(:rooftop_plan) { create(:plan, space: rooftop) }

    it "shows every space's tasks, each under its space's name" do
      plan.space.update!(name: "Berlin Balcony")
      create(:task, plan: plan, title: "Water the basil", due_on: Date.today)
      create(:task, plan: rooftop_plan, title: "Sow the radishes", due_on: Date.today)

      get root_path

      body = response.body
      expect(body).to include("Berlin Balcony", "Rooftop garden", "Water the basil", "Sow the radishes")
      expect(body.index("Berlin Balcony")).to be < body.index("Water the basil")
      expect(body.rindex("Rooftop garden")).to be < body.index("Sow the radishes")
    end

    it "says which space a ripe crop is in" do
      create(:planting, plan: rooftop_plan, crop: create(:crop, name: "Radish"), stage: "harvesting")
      create(:task, plan: plan, due_on: Date.today)

      get root_path

      expect(response.body).to match(/Radish.*Rooftop garden/m)
    end
  end

  it "shows an icon for the kind of task (e.g. watering)" do
    create(:task, plan: plan, kind: "watering", due_on: Date.today)

    get root_path

    expect(response.body).to include("sm-task__kind--watering", "Watering")
  end

  # Tapping the crop on a task opens that crop's page (growth, guide, next steps)
  it "shows the crop's photo on its task card" do
    planting = create(:planting, plan: plan, crop: create(:crop, name: "Basil"))
    create(:task, plan: plan, planting: planting, due_on: Date.today)

    get root_path

    expect(response.body).to match(%r{<img [^>]*class="sm-task__photo"[^>]*src="/assets/crops/basil-}m)
      .or match(%r{<img [^>]*src="/assets/crops/basil-[^"]*"[^>]*class="sm-task__photo"}m)
  end

  it "links the crop's photo on a task to the crop's page" do
    planting = create(:planting, plan: plan, crop: create(:crop, name: "Basil"))
    create(:task, plan: plan, planting: planting, due_on: Date.today)

    get root_path

    expect(response.body).to match(/<a [^>]*class="sm-task__photo-link"[^>]*href="#{planting_path(planting)}"/m)
      .or match(/<a [^>]*href="#{planting_path(planting)}"[^>]*class="sm-task__photo-link"/m)
  end

  it "links the crop name on a task to the crop's page" do
    planting = create(:planting, plan: plan, crop: create(:crop, name: "Pea Shoots"))
    create(:task, plan: plan, planting: planting, due_on: Date.today)

    get root_path

    expect(response.body).to match(/<a [^>]*href="#{planting_path(planting)}"[^>]*>.*?Pea Shoots/m)
  end

  it "has Log harvest at the top" do
    create(:task, plan: plan, due_on: Date.today)

    get root_path

    expect(response.body[%r{<div class="sm-screen-head">.*?</div>\s*</div>}m]).to include(new_harvest_path,
                                                                                          "Log harvest")
  end

  # Each main screen has its own banner photo (ScreensHelper::BANNER_PHOTOS)
  it "uses the microgreens banner on Today and Impact and the balcony on My Space" do
    create(:task, plan: plan, due_on: Date.today)
    banner = ->(name) { %r{<img (?=[^>]*class="sm-hero__photo")(?=[^>]*src="/assets/#{name}-[0-9a-f]+\.jpg")} }

    get root_path
    expect(response.body).to match(banner["crops/microgreens"])
    get space_path(plan.space)
    expect(response.body).to match(banner["my-space"])
    get impact_path
    expect(response.body).to match(banner["crops/microgreens"])
  end

  # Crop and importance on the right, time next to the title, the kind of task in front of the guide
  it "lays out the task card: time by the title, crop and importance on the right, kind before the guide" do
    planting = create(:planting, plan: plan, crop: create(:crop, name: "Garden Cress"), variety: nil)
    task = create(:task, plan: plan, planting: planting, kind: "care", priority: "important",
                         duration_min: 3, due_on: Date.today)
    create(:guide_step, task: task)

    get root_path

    card = response.body[%r{<article class="sm-task.*?</article>}m]
    expect(card[%r{<div class="sm-task__heading">.*?</div>}m]).to include("3 mins")
    expect(card[%r{<div class="sm-task__side">.*?</div>}m]).to match(/Garden Cress.*Important/m)
    guide = card[%r{<summary class="sm-task__guide-summary">.*?</summary>}m]
    expect(guide).to match(/sm-task__kind--care.*Step-by-step guide/m)
  end

  # A new user lands on Today without a plan: one bright card that starts planning straight away
  it "starts planning a space without a plan straight from Today" do
    space = create(:space, user: user, name: "Terrace Berlin")

    get root_path

    expect(response.body).to include("Plan Terrace Berlin with Soilmate", "sm-cta")
    expect(response.body).to match(/<form[^>]*action="#{space_planning_chats_path(space)}"/)
  end

  # Today's weather where the space is, like the iPhone Weather app (WeatherNow, components/weather_card)
  describe "weather card" do
    let(:weather) do
      { temp_c: 12, condition: "Partly cloudy", icon: :cloud_sun, high_c: 15, low_c: 6, rain_chance: 40 }
    end

    def weather_card
      response.body[%r{<section class="sm-weather".*?</section>}m]
    end

    it "shows today's weather: now, the high and low, and the chance of rain" do
      space = plan.space
      allow(WeatherNow).to receive(:new).with(latitude: space.latitude, longitude: space.longitude)
                                        .and_return(instance_double(WeatherNow, call: weather))

      get root_path

      expect(weather_card).to include(space.city, "12°", "Partly cloudy", "H:15°", "L:6°", "40% chance of rain today")
      expect(weather_card).not_to include("forecast") # only today, no list of next days
    end

    it "is shown before there is a plan too" do
      create(:space, user: user)
      allow(WeatherNow).to receive(:new).and_return(instance_double(WeatherNow, call: weather))

      get root_path

      expect(weather_card).to include("12°")
    end

    it "is left out when the weather can't be loaded, and the page still works" do
      plan
      allow(WeatherNow).to receive(:new).and_return(instance_double(WeatherNow, call: nil))

      get root_path

      expect(response).to have_http_status(:ok)
      expect(response.body).not_to include("sm-weather")
    end
  end
end
