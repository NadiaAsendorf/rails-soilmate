require "rails_helper"

RSpec.describe "Today", type: :request do
  include ActiveSupport::Testing::TimeHelpers

  let(:user) { create(:user) }
  let(:plan) { create(:plan, space: create(:space, user: user)) }

  before { sign_in user }

  # "Berlin • Balcony" in the top bar couldn't be clicked: gone, even with one space
  it "has no location pill in the top bar" do
    plan

    get root_path

    expect(response.body[%r{<header class="sm-topbar".*?</header>}m]).not_to include("sm-glass-pill", "Balcony")
  end

  # A new plan's weeks of care arrive ~20 s later (CareTaskPlanJob): Today says so and reloads itself
  it "says the next weeks are being planned, and reloads, while a new plan's care is on its way" do
    plan.update!(created_at: 10.seconds.ago)
    create(:task, plan: plan, due_on: Date.today)

    get root_path

    expect(response.body).to include("Planning your next three weeks", 'data-controller="care-refresh"')
  end

  it "doesn't wait for anything once the care is planned" do
    create(:task, plan: plan, due_on: Date.tomorrow)

    get root_path

    expect(response.body).not_to include("Planning your next three weeks", "care-refresh")
  end

  # Ticked a task on another page, then went Back: the browser must ask again, not show an old copy
  it "is never shown from Turbo's saved copy" do
    plan

    get root_path

    expect(response.body).to include('<meta name="turbo-cache-control" content="no-cache">')
  end

  # The ring in the photo and the missed-tasks fold already show how it's going: no "On Track" pill
  it "has no On Track pill" do
    create(:task, plan: plan, due_on: Date.today)

    get root_path

    expect(response.body).not_to include("On Track")
  end

  # The tasks box can be folded away (to reach the calendar), on every screen; a ▴ button in its header,
  # handled by fold_controller.js, which remembers the choice across the page reloads
  it "lets the tasks box fold" do
    create(:task, plan: plan, due_on: Date.today)

    get root_path

    box = response.body[%r{<section class="sm-card sm-card--list"[^>]*>.*?</section>}m]
    expect(box).to include('data-controller="fold"', 'data-fold-key-value="today-tasks"',
                           'data-action="fold#toggle"', 'aria-expanded="true"', 'data-fold-target="body"')
  end

  # Ripe crops are in the notifications (with a Log harvest link) and Log harvest is at the top:
  # no separate Ready to pick card
  it "has no Ready to pick card" do
    ready = create(:planting, plan: plan, crop: create(:crop, name: "Basil"), stage: "harvesting")

    get root_path

    expect(response.body).not_to include(%(<h2 class="sm-card__title">Ready to pick</h2>))
    expect(response.body).not_to include(new_harvest_path(planting_id: ready.id))
  end

  # The guide opens right in the task card (like "How are these estimated?"), no extra page needed
  it "shows each task's step-by-step guide in an expandable section" do
    task = create(:task, plan: plan, title: "Water the basil", due_on: Date.today)
    create(:guide_step, task: task, position: 2, title: "Water slowly at the base", body: "Until it drips out.")
    create(:guide_step, task: task, position: 1, title: "Feel the soil", body: "Push a finger in 2 cm.",
                        callout_kind: "tip", callout_text: "Morning is best")

    get root_path

    # Only an arrow at the bottom right opens it (the words are for screen readers)
    summary = response.body[%r{<summary class="sm-task__guide-summary">.*?</summary>}m]
    expect(summary).to include(%(<span class="visually-hidden">Show the steps</span>))
    expect(summary).not_to include("Step-by-step guide", "2 steps")
    expect(response.body.index("Feel the soil")).to be < response.body.index("Water slowly at the base")
    expect(response.body).to include("Push a finger in 2 cm.", "Morning is best")
  end

  it "has no guide section for a task without steps" do
    create(:task, plan: plan, title: "Water the basil", due_on: Date.today)

    get root_path

    expect(response.body).not_to include("sm-task__guide")
  end

  # Missed tasks: a small folded card below today's tasks, each with a quick tick
  describe "missed tasks" do
    # Like today's tasks: tick the circle to mark it done. No Skip or Mark as done buttons.
    it "has only the round tick, no Skip or Mark as done buttons" do
      create(:task, plan: plan, title: "Sow the radishes", due_on: Date.yesterday)

      get root_path

      missed = response.body[%r{<details id="missed".*?</details>\s*</div>\s*</section>}m]
      expect(missed).to include('aria-label="Mark as done: Sow the radishes"')
      expect(missed).not_to include("sm-task-row__actions", "Skip", %(value="skipped"))
    end

    # One box: today's tasks, then the missed ones in a fold at its bottom
    it "lists them folded at the bottom of the Today's Plant Care box" do
      create(:task, plan: plan, title: "Water the basil", due_on: Date.today)
      missed = create(:task, plan: plan, title: "Sow the radishes", due_on: Date.yesterday)

      get root_path

      body = response.body
      expect(body).to include('id="missed"', "Missed", "Sow the radishes")
      expect(body.index('id="missed"')).to be > body.index("Water the basil")
      expect(body[/<details id="missed"[^>]*>/]).to include("sm-fold")
      box_pattern = %r{<section class="sm-card sm-card--list"[^>]*>.*?Today&#39;s Plant Care.*</details>\s*</div>}m
      box = body[box_pattern]
      expect(box).to match(/Water the basil.*id="missed"/m)
      expect(body[/<details id="missed"[^>]*>/]).not_to include("open")
      expect(body).to include(task_path(missed))
    end

    # Like the daily task cards, each missed task names its crop
    it "labels each missed task with its crop" do
      planting = create(:planting, plan: plan, crop: create(:crop, name: "Radish"))
      create(:task, plan: plan, planting: planting, title: "Thin the seedlings", due_on: Date.yesterday)

      get root_path

      row = response.body[%r{<summary class="sm-task-row__summary">.*?</summary>}m]
      # tick · photo · title … when · the kind's small icon · the crop's tag, on the right
      expect(row).to match(/Thin the seedlings.*sm-task-row__meta.*sm-task__kind--care.*Radish/m)
    end

    # Like the daily task cards: a round tick first, then the crop's photo and one line that opens
    it "starts each missed task with a round tick, then the crop's photo" do
      planting = create(:planting, plan: plan, crop: create(:crop, name: "Radish"))
      create(:task, plan: plan, planting: planting, title: "Sow the radishes", due_on: Date.yesterday)

      get root_path

      row = response.body[%r{<div class="sm-task-row-quick">.*?</details>}m]
      expect(row).to include('aria-label="Mark as done: Sow the radishes"', "sm-task__box", "sm-task-row__photo")
      expect(row.index("sm-task__check")).to be < row.index("<details")
    end

    it "counts them with a small orange pill" do
      create(:task, plan: plan, title: "Sow the radishes", due_on: Date.yesterday)

      get root_path

      missed = response.body[%r{<details id="missed".*?</summary>}m]
      expect(missed).to include("1 task", "sm-pill--ripe")
      expect(missed).not_to include("sm-card--danger")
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
      expect(body).to include("Calendar", "This week", "Tomorrow", "Thin the radishes")
      expect(body).to include("Feed the tomatoes", "Kale harvest-ready")
      expect(body).not_to include("sm-week-chip--harvest") # no orange dot on the week: the day has the scissors
      expect(body.index("Water the basil")).to be < body.index("Calendar")
    end

    # No harvest banners: the day itself gets a orange scissors icon
    it "marks the day a crop is ready to pick with a orange scissors icon, no banner" do
      create(:planting, plan: plan, crop: create(:crop, name: "Kale"), variety: nil,
                        expected_harvest_on: Date.today + 3)

      get root_path

      expect(response.body).not_to include("sm-week__milestone")
      expect(response.body).to match(/sm-task-row__icon--harvest[^>]*title="Kale harvest-ready"/)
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

    # Calmer than one long strip of 13 weeks: a tab per month, then only that month's weeks (they wrap, no
    # sideways scrolling), then the chosen week's days. The current month is open at first.
    it "groups the weeks by month: a tab per month, each with its own week chips" do
      travel_to Date.new(2026, 12, 10) do
        create(:task, plan: plan, title: "Feed the tomatoes", due_on: Date.new(2027, 1, 20))

        get root_path

        months = response.body[%r{<div class="sm-segmented sm-calendar__months".*?</div>}m]
        expect(months.scan('role="tab"').size).to eq(2) # care planned until 20 January: no February or March
        expect(months).to match(/December.*January/m)
        expect(months[/<button[^>]*aria-selected="true"[^>]*>.*?</m]).to include("December")
        january = response.body[%r{<div id="calendar-month-1"[^>]*>.*?<!-- /month -->}m]
        expect(january).to include("hidden", "sm-calendar__weeks", "Feed the tomatoes")
        expect(response.body).not_to include("scroll-snap")
      end
    end

    it "says until when the daily care is planned, and that it's planned three weeks at a time" do
      create(:task, plan: plan, due_on: Date.today + 20)

      get root_path

      expect(response.body).to include("Daily care is planned until #{(Date.today + 20).strftime('%-d %B')}")
      expect(response.body).to include("three weeks ahead", "every night")
    end

    # Weeks after the planned care with nothing in them aren't shown, nor are months left empty; with one month
    # left there are no month tabs
    it "shows only the weeks and months that have something planned" do
      travel_to Date.new(2026, 12, 10) do
        create(:task, plan: plan, due_on: Date.new(2026, 12, 12))

        get root_path

        expect(response.body).not_to include("calendar-month-1", "Planned soon", "January", "sm-calendar__months")
        expect(response.body).to include("This week")
      end
    end
  end

  # The ring in the photo already counts today's tasks
  it "has no Daily Tasks card" do
    create(:task, plan: plan, due_on: Date.today, status: "done", duration_min: 5)
    create(:task, plan: plan, due_on: Date.today, duration_min: 10)
    plan.update!(estimated_harvest_g: 1400)

    get root_path

    body = response.body
    expect(body).to include("1/2") # the ring
    expect(body).not_to include("sm-donut", ">Daily Tasks<")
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

    # The ring in the photo already counts the day's tasks: no "2 to go" on the box, no "2 left" for one space
    it "has no count on the box, and none by the space's name when only one space has tasks today" do
      rooftop_plan
      2.times { create(:task, plan: plan, due_on: Date.today) }

      get root_path

      expect(response.body).not_to include("2 to go", "2 left")
    end

    # Each space's tasks fold away under its name (open at first), the arrow on the right like every fold
    it "folds each space's tasks under its name" do
      plan.space.update!(name: "Berlin Balcony")
      create(:task, plan: plan, title: "Water the basil", due_on: Date.today)
      create(:task, plan: rooftop_plan, title: "Sow the radishes", due_on: Date.today)

      get root_path

      folds = response.body.scan(%r{<details class="sm-fold sm-today-group" open>.*?</details>}m)
      expect(folds.size).to eq(2)
      expect(folds.first).to match(%r{<summary class="sm-fold__summary">.*Berlin Balcony.*</summary>.*Water the basil}m)
      expect(folds.last).to match(%r{<summary class="sm-fold__summary">.*Rooftop garden.*</summary>.*Sow the radishes}m)
    end

    it "counts each space's tasks when several spaces have tasks today" do
      2.times { create(:task, plan: plan, due_on: Date.today) }
      create(:task, plan: rooftop_plan, due_on: Date.today)

      get root_path

      expect(response.body).to include("2 left", "1 left")
      expect(response.body).not_to include("3 to go")
    end
  end

  # Two garlic tasks in one space: one card for the garlic, both icons top right, each task its own tick,
  # their steps together behind one arrow
  it "puts a crop's tasks together on one card" do
    garlic = create(:planting, plan: plan, crop: create(:crop, name: "Garlic"), variety: nil)
    water = create(:task, plan: plan, planting: garlic, kind: "watering", title: "Water the garlic", due_on: Date.today)
    mulch = create(:task, plan: plan, planting: garlic, kind: "maintenance", title: "Top up the mulch",
                          due_on: Date.today)
    create(:guide_step, task: water, title: "Water at the base")
    create(:guide_step, task: mulch, title: "Spread 3 cm of straw")

    get root_path

    cards = response.body.scan(%r{<article class="sm-task.*?</article>}m)
    expect(cards.size).to eq(1)
    card = cards.first
    expect(card).to include("sm-task--crop", "Garlic", "Water the garlic", "Top up the mulch")
    corner = card[%r{<div class="sm-task__corner">.*?</div>}m]
    expect(corner).to match(/sm-task__kind--watering.*sm-task__kind--maintenance/m)
    expect(card).to include(task_path(water), task_path(mulch))
    # Each task opens to its own steps, right under it
    subtasks = card.scan(%r{<li class="sm-task__subtask.*?</li>}m)
    expect(subtasks.first).to match(/Water the garlic.*<details class="sm-task__guide.*Water at the base/m)
    expect(subtasks.last).to match(/Top up the mulch.*<details class="sm-task__guide.*Spread 3 cm of straw/m)
  end

  # Nothing grows without the seeds: "Get your seeds and supplies" is the first card, and it opens to the
  # plan's shopping list
  it "puts the supplies task first, opening to the shopping list" do
    basil = create(:planting, plan: plan, crop: create(:crop, name: "Basil"), variety: nil)
    create(:task, plan: plan, planting: basil, title: "Sow the basil", due_on: Date.today)
    create(:task, plan: plan, planting: nil, title: Task::SUPPLIES_TITLE, due_on: Date.today)

    get root_path

    cards = response.body.scan(%r{<article class="sm-task.*?</article>}m)
    expect(cards.first).to include(Task::SUPPLIES_TITLE)
    expect(cards.first[%r{<details class="sm-task__guide">.*</details>}m]).to include("Basil", "Watering can")
  end

  # A ticked card is crossed out already: no "Done" pill on it
  it "has no Done pill on a ticked task card" do
    create(:task, plan: plan, title: "Water the kale", due_on: Date.today, status: "done")

    get root_path

    card = response.body[%r{<article class="sm-task sm-task--done.*?</article>}m]
    expect(card).to include("Water the kale")
    expect(card).not_to match(/sm-pill[^>]*>\s*Done/)
  end

  it "shows an icon for the kind of task (e.g. watering)" do
    create(:task, plan: plan, kind: "watering", due_on: Date.today)

    get root_path

    expect(response.body).to include("sm-task__kind--watering")
  end

  # Calm cards: the crop's tag top right next to the kind's icon, no time of day, the kind as an icon only
  # (its name is a tooltip, the guide says the rest)
  it "keeps the task card calm: crop tag by the kind's icon, no time of day, kind icon only" do
    planting = create(:planting, plan: plan, crop: create(:crop, name: "Kale"), variety: nil)
    create(:task, plan: plan, planting: planting, kind: "watering", title: "Water the kale",
                  time_of_day: "morning", due_on: Date.today)

    get root_path

    card = response.body[%r{<article class="sm-task.*?</article>}m]
    expect(card[%r{<div class="sm-task__corner">.*?</div>\s*</div>}m]).to match(/Kale.*sm-task__kind--watering/m)
    expect(card).not_to include("Morning")
    expect(card[%r{<span class="sm-task__kind[^>]*>.*?</span>}m]).not_to include("Watering<")
  end

  # Weather alerts go to the bell's notifications, not Today's care list
  it "leaves weather alerts out of today's tasks" do
    create(:task, plan: plan, kind: "weather_alert", title: "Cold night ahead", due_on: Date.today)

    get root_path

    expect(response.body[/<div class="sm-sheet.*/m]).not_to include("Cold night ahead")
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
  it "uses the microgreens banner on Today, the balcony on My Space and the cabbage on Impact" do
    create(:task, plan: plan, due_on: Date.today)
    banner = ->(name) { %r{<img (?=[^>]*class="sm-hero__photo")(?=[^>]*src="/assets/#{name}-[0-9a-f]+\.jpg")} }

    get root_path
    expect(response.body).to match(banner["crops/microgreens"])
    get space_path(plan.space)
    expect(response.body).to match(banner["my-space"])
    get impact_path
    expect(response.body).to match(banner["landing-cabbage"])
  end

  # The title and its time top left, the crop tag then the kind's icon top right (no Important pill: every card
  # lines up the same), an arrow for the guide
  it "lays out the task card: title and time on the left, crop tag and kind's icon top right" do
    planting = create(:planting, plan: plan, crop: create(:crop, name: "Garden Cress"), variety: nil)
    task = create(:task, plan: plan, planting: planting, kind: "care", priority: "important",
                         duration_min: 3, due_on: Date.today)
    create(:guide_step, task: task)

    get root_path

    card = response.body[%r{<article class="sm-task.*?</article>}m]
    expect(card[%r{<div class="sm-task__heading">.*?</div>}m]).to include("3 mins")
    corner = card[%r{<div class="sm-task__corner">.*?</div>\s*</div>}m]
    expect(corner).to match(/Garden Cress.*sm-task__kind--care/m) # the icon in the very corner
    expect(card).not_to include("Important", "sm-task__tags")
  end

  # A new user lands on Today without a plan: one bright card that starts planning straight away
  it "starts planning a space without a plan straight from Today" do
    space = create(:space, user: user, name: "Terrace Berlin")

    get root_path

    expect(response.body).to include("Plan Terrace Berlin with Soilmate", "sm-cta")
    expect(response.body).to match(/<form[^>]*action="#{space_planning_chats_path(space)}"/)
  end

  # Today's weather where the space is: a see-through pill in the top bar, right of the Soilmate name
  # (WeatherNow, components/weather_pill). No weather card in the page.
  describe "weather" do
    let(:weather) do
      { temp_c: 12, condition: "Partly cloudy", icon: :cloud_sun, high_c: 15, low_c: 6, rain_chance: 40 }
    end

    def weather_card
      response.body[%r{<header class="sm-topbar".*?</header>}m][%r{<span class="sm-weather-pill".*?</span>\s*</span>}m]
    end

    it "shows today's weather: now, the high and low, and the chance of rain" do
      space = plan.space
      allow(WeatherNow).to receive(:new).with(latitude: space.latitude, longitude: space.longitude)
                                        .and_return(instance_double(WeatherNow, call: weather))

      get root_path

      expect(weather_card).to include(space.city, "12°", "Partly cloudy", "H 15°", "L 6°", "40% rain")
      expect(weather_card).not_to include("forecast") # only today, no list of next days
    end

    # In the top bar, right after the Soilmate name, and not as a card in the page
    it "sits in the top bar next to the Soilmate name, not in the page" do
      plan
      allow(WeatherNow).to receive(:new).and_return(instance_double(WeatherNow, call: weather))

      get root_path

      topbar = response.body[%r{<header class="sm-topbar".*?</header>}m]
      expect(topbar).to match(/Soilmate.*sm-weather-pill/m)
      expect(response.body[/<div class="sm-sheet.*/m]).not_to include("sm-weather")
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

  # One column, full width: today's tasks first (two columns of cards on laptops, sm-task-grid), the calendar below
  it "puts today's tasks in a full-width grid with the calendar below" do
    create(:task, plan: plan, title: "Water the basil", due_on: Date.today)

    get root_path

    expect(response.body).not_to include("sm-split")
    expect(response.body).to match(/<div class="sm-task-grid">.*Water the basil.*>Calendar</m)
  end

  # Ticking a missed task reloads Today: the Missed card stays open where it was
  it "keeps the Missed card open after ticking one of its tasks" do
    create(:task, plan: plan, title: "Sow the radishes", due_on: Date.yesterday)
    other = create(:task, plan: plan, title: "Thin the carrots", due_on: Date.yesterday)

    get root_path
    expect(response.body).to include(%(name="open" value="missed"))

    patch task_path(other), params: { task: { status: "done" }, open: "missed" },
                            headers: { "HTTP_REFERER" => root_url }
    follow_redirect!

    expect(response.body[/<details id="missed"[^>]*>/]).to include("open")
  end

  # Ticking a task plays a little celebration before the page reloads (task_done_controller.js):
  # only when marking it done, not when undoing it
  describe "the done celebration" do
    it "is on the tick of a task still to do" do
      create(:task, plan: plan, title: "Water the basil", due_on: Date.today)

      get root_path

      form = response.body[/<form[^>]*sm-task__form[^>]*>/]
      expect(form).to include('data-controller="task-done"', "submit-&gt;task-done#celebrate")
    end

    it "isn't on the tick of a task already done (that one undoes it)" do
      create(:task, plan: plan, title: "Water the basil", due_on: Date.today, status: "done")

      get root_path

      expect(response.body[/<form[^>]*sm-task__form[^>]*>/]).not_to include("task-done")
    end
  end
end
