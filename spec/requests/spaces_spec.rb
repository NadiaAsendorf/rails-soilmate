require "rails_helper"

RSpec.describe "My Space", type: :request do
  let(:user) { create(:user) }
  let(:space) { create(:space, user: user, sun_hours_per_day: 6.5) }
  let(:plan) { create(:plan, space: space) }

  before { sign_in user }

  it "opens each crop's own page from its card, with a coloured stage" do
    planting = create(:planting, plan: plan, crop: create(:crop, name: "Basil"), stage: "harvesting")

    get space_path(space)

    expect(response.body).to include(planting_path(planting), "Ready to pick", "sm-pill--spark")
  end

  it "uses its own banner photo" do
    get space_path(space)

    banner = %r{<img (?=[^>]*class="sm-hero__photo")(?=[^>]*src="/assets/my-space-[0-9a-f]+\.jpg")}
    expect(response.body).to match(banner)
  end

  it "shows the sun hours in the page instead of in the photo banner" do
    get space_path(space)

    expect(response.body).to include("6.5 h a day")
    expect(response.body).not_to include("sm-ring")
  end

  it "offers Log harvest right on the card of a crop that is ready to pick" do
    ready = create(:planting, plan: plan, crop: create(:crop, name: "Basil"), stage: "harvesting")
    growing = create(:planting, plan: plan, crop: create(:crop, name: "Kale"), stage: "growing")

    get space_path(space)

    ready_button = /<a (?=[^>]*sm-btn--pop)(?=[^>]*href="#{Regexp.escape(new_harvest_path(planting_id: ready.id))}")/
    expect(response.body).to match(ready_button)
    expect(response.body).not_to include(new_harvest_path(planting_id: growing.id))
    # The button gets its own row, so it never covers the crop's name or "Ready to pick"
    expect(response.body.scan("sm-crop-tile--with-action").size).to eq(1)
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
    expect(response.body).to include("Water the basil", edit_plan_path(plan), "New plan", new_plan_path)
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

  # One row at the top, all in the same lime button as Log harvest
  it "puts Add a space, New plan and Log harvest side by side in the title row, the same style" do
    create(:planting, plan: plan)

    get space_path(space)

    header = response.body[%r{<div class="sm-screen-head">.*?</div>\s*</div>}m]
    in_order = /#{new_space_path}.*Add a space.*#{new_plan_path}.*New plan.*#{new_harvest_path}.*Log harvest/m
    expect(header).to match(in_order)
    expect(header.scan(%(class="sm-btn sm-btn--pop")).size).to eq(3)
  end

  # Unlike Today's calendar, the days don't fold: their tasks always show
  it "always shows each calendar day's tasks, without a toggle" do
    create(:task, plan: plan, title: "Water the basil", due_on: Date.today)

    get space_path(space)

    expect(response.body).to include("sm-day sm-day--open", "Water the basil")
    expect(response.body).not_to include(%(<details class="sm-day">))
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

  describe "several spaces" do
    let!(:allotment) { create(:space, user: user, name: "Allotment", kind: "garden") }

    it "lists my other spaces on My Space, and lets me add one" do
      get space_path(space)

      expect(response.body).to include("Allotment", new_space_path, "Add a space")
    end

    it "remembers the space I opened, for Today and the tab bar" do
      create(:plan, space: allotment, title: "Allotment veg")

      get space_path(allotment)
      get today_path

      expect(response.body).to include("Berlin • Garden") # the allotment, not the balcony
      expect(response.body).to include(%(href="#{space_path(allotment)}"))
    end

    it "makes a newly added space the current one" do
      post spaces_path, params: { space: { name: "Terrace", kind: "terrace", city: "Berlin" } }
      get today_path

      expect(response.body).to include(%(href="#{space_path(Space.find_by(name: 'Terrace'))}"))
    end
  end

  # The set-up questions: how the user really grows, so plans and alerts fit
  describe "the set-up and photo" do
    it "asks how I grow, about light and weather, and for an optional photo" do
      get new_space_path

      expect(response.body).to include("How you grow", "Raised bed", "Windowsill (indoors)",
                                       "space[growing_method]", "space[soil_depth]", "space[covered]",
                                       "space[wind]", "space[water_access]", "space[photo]",
                                       'data-controller="photo-upload"')
    end

    it "saves the set-up and the photo of a new space" do
      post spaces_path, params: { space: {
        name: "Herb corner", kind: "balcony", city: "Berlin", latitude: 52.52, longitude: 13.4,
        growing_method: "raised_bed", soil_depth: "deep", covered: "true", wind: "windy",
        water_access: "carry_water", photo: fixture_file_upload("space.jpg", "image/jpeg")
      } }

      created = Space.find_by(name: "Herb corner")
      expect(created).to have_attributes(growing_method: "raised_bed", soil_depth: "deep", covered: true,
                                         wind: "windy", water_access: "carry_water")
      expect(created.photo).to be_attached
    end

    it "saves 'Not sure' as nothing" do
      space.update!(wind: "windy", covered: true)

      patch space_path(space), params: { space: { wind: "", covered: "" } }

      expect(space.reload).to have_attributes(wind: nil, covered: nil)
    end

    it "shows the saved choices when editing" do
      space.update!(growing_method: "grow_bags")

      get edit_space_path(space)

      expect(response.body).to match(/value="grow_bags"[^>]*checked/)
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
      heading = ->(name) { %(sm-section-head__title">#{name}<) }
      expect(body).to match(/#{heading['Berlin Balcony']}.*Basil.*#{heading['Rooftop garden']}.*Radish/m)
    end

    it "folds each space's details, plan and estimates into its own expandable card, this space open" do
      rooftop_plan

      get space_path(space)

      details = response.body.scan(%r{<details class="sm-card sm-expand sm-space-details".*?</details>}m)
      expect(details.size).to eq(2)
      expect(details.first).to include("Berlin Balcony", "6.5 h", plan.title, "≈")
      expect(details.last).to include("Rooftop garden", "Rooftop salads")
      expect(details.first[/<details[^>]*>/]).to include("open")
      expect(details.last[/<details[^>]*>/]).not_to include("open")
    end

    it "has Edit space and Edit plan in each space's card" do
      chat = create(:chat, user: user, kind: "planning", space: rooftop, plan: rooftop_plan)

      get space_path(space)

      expect(response.body).to include(edit_space_path(space), edit_space_path(rooftop))
      # Edit plan reopens the planning chat the plan was approved in, or the plan form for a quick plan
      expect(response.body).to include(chat_path(chat), edit_plan_path(plan))
    end

    # Size, sun and what the plants grow in as a compact fact list, instead of "x m² planted of y"
    it "shows the space's own photo in its card (the banner is the same on every main screen)" do
      space.photo.attach(fixture_file_upload("space.jpg", "image/jpeg"))

      get space_path(space)

      details = response.body[%r{<details class="sm-card sm-expand sm-space-details".*?</details>}m]
      expect(details).to include("sm-space-details__photo")
    end

    it "shows the space's size, sun and container as facts" do
      space.update!(area_m2: 6, sun_hours_per_day: 6.5, growing_method: "raised_bed", soil_depth: "deep")

      get space_path(space)

      details = response.body[%r{<details class="sm-card sm-expand sm-space-details".*?</details>}m]
      expect(details).to include("sm-facts", "Size", "6 m²", "Sun", "6.5 h a day", "Growing in", "Raised bed",
                                 "Deep soil")
      expect(details).not_to include("planted")
    end

    # Same look as Impact's "This season": icon rows, not stat tiles
    it "shows the plan's estimates as icon rows, like on Impact" do
      plan.update!(estimated_harvest_g: 700, estimated_co2_saved_g: 500, estimated_money_saved_cents: 3300,
                   estimated_veg_share_percent: 0)

      get space_path(space)

      details = response.body[%r{<details class="sm-card sm-expand sm-space-details".*?</details>}m]
      expect(details).to include("Expected harvest", "≈ 0.7 kg", "CO₂ saved", "≈ 0.5 kg", "Saved on groceries",
                                 "≈ €33", "Of a year&#39;s veg", "under 1%", "this season")
      expect(details).not_to include("sm-stat-grid")
    end

    it "uses icon buttons, with labels for screen readers, for editing and deleting" do
      get space_path(space)

      details = response.body[%r{<details class="sm-card sm-expand sm-space-details".*?</details>}m]
      expect(details).to include('aria-label="Edit Berlin Balcony"', 'aria-label="Edit plan"',
                                 'aria-label="Delete plan"', "sm-btn--icon")
      expect(details).not_to match(/>\s*(Edit space|Edit plan|Delete plan)\s*</)
    end

    # The same calendar as under Today, from today on
    it "shows the calendar of all spaces: tasks as compact rows with their kind and space" do
      create(:task, plan: rooftop_plan, kind: "watering", title: "Water the radish", due_on: Date.today)

      get space_path(space)

      expect(response.body).to include("Calendar", "This week")
      row = response.body[%r{<details class="sm-task-row.*?</details>}m]
      expect(row).to include("sm-task-row__icon--watering", "Water the radish", "Rooftop garden")
    end

    it "lets me choose the space when I start a new plan" do
      rooftop

      get space_path(space)
      expect(response.body).to include(%(href="#{new_plan_path}"))

      get new_plan_path
      expect(response.body).to include("Which space do you want to plan?", "Berlin Balcony", "Rooftop garden")
    end
  end

  # A clearly new screen (photo banner + sheet), not the profile page scrolled up
  it "opens Add a space as its own screen with a photo banner and a way back" do
    get new_space_path

    expect(response.body).to include("sm-hero", "sm-sheet", "Add a space", "sm-back")
  end
end
