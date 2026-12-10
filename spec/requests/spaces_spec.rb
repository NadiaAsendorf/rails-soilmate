require "rails_helper"

RSpec.describe "My Space", type: :request do
  let(:user) { create(:user) }
  let(:space) { create(:space, user: user, sun_hours_per_day: 6.5) }
  let(:plan) { create(:plan, space: space) }

  before { sign_in user }

  it "opens each crop's own page from its card, with a coloured stage" do
    planting = create(:planting, plan: plan, crop: create(:crop, name: "Basil"), stage: "harvesting",
                                 stage_chosen: true)

    get space_path(space)

    expect(response.body).to include(planting_path(planting), "Harvest-ready", "sm-pill--ripe")
  end

  it "uses its own banner photo" do
    get space_path(space)

    banner = %r{<img (?=[^>]*class="sm-hero__photo")(?=[^>]*src="/assets/my-space-[0-9a-f]+\.jpg")}
    expect(response.body).to match(banner)
  end

  it "keeps the sun hours out of the photo banner (they're in the live garden's Edit space form)" do
    get space_path(space)

    expect(response.body).to include('name="space[sun_hours_per_day]"', 'value="6.5"')
    expect(response.body).not_to include("sm-ring")
  end

  # Folded, a space's card shows only its header: the name and the line under it
  it "keeps the space's header simple: only its name and crop count" do
    create(:planting, plan: plan, crop: create(:crop, name: "Kale"), area_m2: 1, stage: "growing", stage_chosen: true)

    get space_path(space)

    head = response.body[%r{<summary class="sm-expand__summary sm-space-head".*?</summary>}m]
    expect(head).to include(space.name, "1 crop")
    expect(head).not_to include("Change my plan", "Active plan", "sm-live-garden", "Size", plan.title,
                                edit_space_path(space))
  end

  # One Log harvest button, top right: none on the crop cards
  it "has no Log harvest button on a ready crop's card" do
    ready = create(:planting, plan: plan, crop: create(:crop, name: "Basil"), stage: "harvesting", stage_chosen: true)

    get space_path(space)

    expect(response.body).not_to include(new_harvest_path(planting_id: ready.id), "sm-crop-tile--with-action")
    expect(response.body).to include(new_harvest_path)
  end

  it "no longer shows the weekly dedication or the planter layout (those live elsewhere)" do
    get space_path(space)

    expect(response.body).not_to include("Weekly Dedication", "Modular planter layout")
  end

  # Only the space and its plan's actions (no plan row): estimates live on Impact, tasks on Today
  it "shows the active plan's actions, without its name, estimates or tasks" do
    plan.update!(title: "Balcony herbs", summary: "Herbs for pasta.", estimated_harvest_g: 6000)
    create(:task, plan: plan, title: "Water the basil", due_on: Date.today)

    get space_path(space)

    expect(response.body).to include("Active plan", space_planning_chats_path(space, plan_id: plan.id))
    expect(response.body).not_to include("Balcony herbs", "≈ 6 kg", "How are these estimated?", "Water the basil")
  end

  it "invites me to make a plan when there is none" do
    get space_path(space)

    expect(response.body).to include("No plan yet", space_planning_chats_path(space))
  end

  it "has Log harvest in lime at the top, and no weather button" do
    create(:planting, plan: plan)

    get space_path(space)

    header = response.body[%r{<div class="sm-screen-head">.*?</div>\s*</div>}m]
    expect(header).to include(new_harvest_path, "sm-btn--pop", "Log harvest")
    expect(response.body).not_to include("Check the weather")
    expect(response.body).not_to include("sm-weather") # the weather card is on Today
  end

  # Adding a space or a plan lives on My spaces / My plans (avatar menu): only Log harvest here
  it "has only Log harvest in the title row" do
    create(:planting, plan: plan)

    get space_path(space)

    header = response.body[%r{<div class="sm-screen-head">.*?</div>\s*</div>}m]
    expect(header).to include(new_harvest_path, "Log harvest")
    expect(header).not_to include(new_space_path, new_plan_path)
  end

  # The calendar is on Today already
  it "has no calendar" do
    create(:task, plan: plan, title: "Water the basil", due_on: Date.today)

    get space_path(space)

    expect(response.body).not_to include("sm-calendar", "sm-day", "Water the basil")
  end

  # Tasks ticked from here (the garden's red !) must show on Today, and Back must not bring an old copy
  it "is never shown from Turbo's saved copy" do
    get space_path(space)

    expect(response.body).to include('<meta name="turbo-cache-control" content="no-cache">')
  end

  # One card per space: its header, then its crops, its live garden and its shopping list, all together
  it "puts each space's crops and live garden inside its card, under its header" do
    create(:planting, plan: plan, crop: create(:crop, name: "Basil"))

    get space_path(space)

    card = response.body[%r{<details class="sm-card sm-expand sm-space-card" open.*?<!-- /space card -->}m]
    expect(card).to match(%r{<summary class="sm-expand__summary sm-space-head".*</summary>.*sm-tile-grid.*Basil}m)
    expect(card).to include('<section class="sm-live-garden', "Edit space")
    expect(response.body).not_to include("sm-split__side")
  end

  describe "editing a space" do
    it "shows the form with the current values" do
      get edit_space_path(space)

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Edit your space", space.name, "space[area_m2]")
    end

    it "saves the changes and goes back to My Space" do
      patch space_path(space), params: { space: { area_m2: 8.5, sun_hours_per_day: 4 } }

      expect(space.reload).to have_attributes(area_m2: 8.5, sun_hours_per_day: 4)
      expect(response).to redirect_to(space_path(space))
    end

    it "finds the new location when the city changes" do
      lisbon = instance_double(CityLocator, call: { latitude: 38.7, longitude: -9.1 })
      allow(CityLocator).to receive(:new).with("Lisbon").and_return(lisbon)

      patch space_path(space), params: { space: { city: "Lisbon" } }

      expect(space.reload).to have_attributes(city: "Lisbon", latitude: 38.7, longitude: -9.1)
    end

    it "shows what's wrong" do
      patch space_path(space), params: { space: { name: "" } }

      expect(response).to have_http_status(:unprocessable_entity)
    end

    it "doesn't let me edit someone else's space" do
      other = create(:space, name: "Not mine")

      patch space_path(other), params: { space: { name: "Hacked" } }

      expect(other.reload.name).to eq("Not mine")
      expect(response).to redirect_to(root_path)
    end

    it "is linked from My Space" do
      get space_path(space)

      expect(response.body).to include(edit_space_path(space))
    end
  end

  describe "deleting a space" do
    it "deletes the space with its plans, tasks and harvests, and goes back to My spaces" do
      planting = create(:planting, plan: plan)
      create(:task, plan: plan, planting: planting)
      create(:harvest, planting: planting)

      expect { delete space_path(space) }
        .to change(Space, :count).by(-1)
        .and change(Plan, :count).by(-1)
        .and change(Task, :count).by(-1)
        .and change(Harvest, :count).by(-1)
      expect(response).to redirect_to(spaces_path)
      expect(response).to have_http_status(:see_other)
      expect(flash[:notice]).to include(space.name)
    end

    it "moves Today and the tab bar to my other space" do
      other = create(:space, user: user, name: "Allotment")
      get space_path(space) # the deleted space was the current one

      delete space_path(space)
      get today_path

      expect(response.body).to include(%(href="#{space_path(other)}"))
    end

    it "doesn't let me delete someone else's space" do
      other = create(:space, name: "Not mine")

      expect { delete space_path(other) }.not_to change(Space, :count)
      expect(response).to redirect_to(root_path)
    end

    it "has a bin on My spaces that asks first and says what goes with it" do
      space
      get spaces_path

      expect(response.body).to include(%(action="#{space_path(space)}"), 'name="_method" value="delete"',
                                       "Delete space", "data-turbo-confirm")
      expect(response.body).to include("Its plans, tasks and logged harvests go with it")
    end
  end

  describe "several spaces" do
    let!(:allotment) { create(:space, user: user, name: "Allotment", kind: "garden") }

    it "lists my other spaces on My Space" do
      get space_path(space)

      expect(response.body).to include("Allotment")
    end

    it "remembers the space I opened, for Today and the tab bar" do
      create(:plan, space: allotment, title: "Allotment veg")

      get space_path(allotment)
      get today_path

      expect(response.body).to include(%(href="#{space_path(allotment)}")) # the tab bar's My Space: the allotment
    end

    it "makes a newly added space the current one" do
      post spaces_path, params: { space: { name: "Terrace", kind: "terrace", city: "Berlin" } }
      get today_path

      expect(response.body).to include(%(href="#{space_path(Space.find_by(name: 'Terrace'))}"))
    end
  end

  # The set-up questions: how the user really grows, so plans and alerts fit
  describe "the set-up and photo" do
    it "asks how I grow and about light and weather" do
      get new_space_path

      expect(response.body).to include("How you grow", "Raised bed", "Windowsill (indoors)",
                                       "space[growing_methods][]", "space[soil_depth]", "space[covered]",
                                       "space[wind]", "space[water_access]")
    end

    # The photo isn't used for advice yet, so the form doesn't ask for one (onboarding still offers it)
    it "doesn't ask for a photo" do
      get new_space_path

      expect(response.body).not_to include("space[photo]", 'data-controller="photo-upload"')
    end

    it "saves the set-up of a new space" do
      post spaces_path, params: { space: {
        name: "Herb corner", kind: "balcony", city: "Berlin", latitude: 52.52, longitude: 13.4,
        growing_methods: %w[raised_bed vertical], soil_depth: "deep", covered: "true", wind: "windy",
        water_access: "carry_water"
      } }

      created = Space.find_by(name: "Herb corner")
      expect(created).to have_attributes(growing_methods: %w[raised_bed vertical], soil_depth: "deep", covered: true,
                                         wind: "windy", water_access: "carry_water")
    end

    it "saves 'Not sure' as nothing" do
      space.update!(wind: "windy", covered: true)

      patch space_path(space), params: { space: { wind: "", covered: "" } }

      expect(space.reload).to have_attributes(wind: nil, covered: nil)
    end

    it "shows the saved choices when editing" do
      space.update!(growing_methods: %w[grow_bags pots])

      get edit_space_path(space)

      expect(response.body).to match(/value="grow_bags"[^>]*checked/)
      expect(response.body).to match(/value="pots"[^>]*checked/)
    end
  end

  # Every space on one page: its plants under its name, its details folded in a card on the side
  describe "several spaces on one page" do
    let(:rooftop) { create(:space, user: user, name: "Rooftop garden") }
    let(:rooftop_plan) { create(:plan, space: rooftop, title: "Rooftop salads") }

    before do
      space.update!(name: "Berlin Balcony")
      create(:planting, plan: plan, crop: create(:crop, name: "Basil"))
    end

    it "titles each group of plants with its space's name" do
      radish = create(:planting, plan: rooftop_plan, crop: create(:crop, name: "Radish"))

      get space_path(space)

      body = response.body
      expect(body).not_to include("Growing now", "In Rooftop garden")
      expect(body).to include("Basil", "Radish", planting_path(radish))
      heading = ->(name) { %(sm-card__title">#{name}<) }
      expect(body).to match(/#{heading['Berlin Balcony']}.*Basil.*#{heading['Rooftop garden']}.*Radish/m)
    end

    # Each space's card folds away with the arrow top right, down to its header; open at first
    it "gives each space its own folding card, open at first" do
      rooftop_plan

      get space_path(space)

      cards = response.body.scan('<details class="sm-card sm-expand sm-space-card" open')
      expect(cards.size).to eq(2)
      heads = response.body.scan(%r{<summary class="sm-expand__summary sm-space-head".*?</summary>}m)
      expect(heads.first).to include("Berlin Balcony")
      expect(heads.last).to include("Rooftop garden")
    end

    # Edit space: the live garden's Edit space dialog, which links to the full space form
    it "has Edit space and Edit plan in each space's card" do
      chat = create(:chat, user: user, kind: "planning", space: rooftop, plan: rooftop_plan)

      get space_path(space)

      expect(response.body).to include(edit_space_path(space), edit_space_path(rooftop))
      # Change my plan reopens the planning chat the plan was approved in, or starts one for it (a quick plan)
      expect(response.body).to include(chat_path(chat), space_planning_chats_path(space, plan_id: plan.id))
      expect(response.body).not_to include(edit_plan_path(plan))
    end

    # Deleting a plan lives in its chat or its form, next to Approve / Save, not on My Space
    it "has no Delete plan button on My Space" do
      get space_path(space)

      expect(response.body).not_to include("Delete plan")
    end

    # A pencil alone wasn't clear: changing the plan is spelled out, with the AI's sparkles. It sits in the
    # card's header next to the Active plan pill, small, in soft green like Edit space.
    it "spells out Change my plan next to the Active plan pill, in soft green" do
      get space_path(space)

      head = response.body[%r{<summary class="sm-expand__summary sm-space-head".*?</summary>}m]
      actions = response.body[%r{<div class="sm-space-head__actions">.*?</div>}m]
      expect(actions).to include("Active plan", 'class="sm-btn sm-btn--soft sm-btn--sm"')
      expect(actions).not_to include("sm-btn--spark")
      expect(actions).to match(%r{</svg>Change my plan}) # icon + words
      expect(head).not_to include('aria-label="Edit plan"')
    end

    # Location pills ("Berlin • Balcony", "2 spaces") couldn't be clicked: gone from the top bar
    it "doesn't show a location pill in the top bar" do
      rooftop_plan

      topbar = -> { response.body[%r{<header class="sm-topbar".*?</header>}m] }
      get space_path(space)
      expect(topbar.call).not_to include("sm-glass-pill")

      get today_path
      expect(topbar.call).not_to include("sm-glass-pill")
    end

    it "lets me choose the space when I start a new plan" do
      rooftop

      get new_plan_path
      expect(response.body).to include("Which space do you want to plan?", "Berlin Balcony", "Rooftop garden")
    end
  end

  # A clearly new screen (photo banner + sheet), not the profile page scrolled up
  it "opens Add a space as its own screen with a photo banner and a way back" do
    get new_space_path

    expect(response.body).to include("sm-hero", "sm-sheet", "Add a space", "sm-back")
  end

  # My spaces (avatar menu): every space, with Add a space and New plan
  describe "My spaces page" do
    it "lists every space with a way to open and edit it, and lets me add a space or a plan" do
      space
      other = create(:space, user: user, name: "Rooftop garden")

      get spaces_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include(space.name, "Rooftop garden", space_path(other), edit_space_path(other),
                                       new_space_path, "Add a space", new_plan_path, "New plan", "sm-back")
    end

    # On phones the two buttons get their own row under the title (.sm-screen-head__actions)
    it "puts Add a space and New plan together in the header's actions" do
      create(:space, user: user)

      get spaces_path

      actions = response.body[%r{<div class="sm-screen-head__actions">.*?</div>}m]
      expect(actions).to include(new_space_path, "Add a space", new_plan_path, "New plan")
    end

    it "doesn't list other people's spaces" do
      create(:space, name: "Not mine")

      get spaces_path

      expect(response.body).not_to include("Not mine")
    end
  end
end
