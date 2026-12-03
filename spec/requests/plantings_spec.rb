require "rails_helper"

RSpec.describe "Plantings", type: :request do
  include ActiveSupport::Testing::TimeHelpers

  let(:user) { create(:user) }
  let(:plan) { create(:plan, space: create(:space, user: user), title: "Balcony herbs") }
  let(:basil) do
    create(:crop, name: "Basil", category: "herb",
                  watch_out: "Cold nights turn leaves black.",
                  ready_sign: "Pick once it has 3–4 pairs of leaves.",
                  care_tip: "Pinch off the top pair of leaves every week.",
                  story: "Basil comes from tropical Asia.", yield_g_per_m2: 1000,
                  origin: "Tropical Asia and India", how_to_sow: "Sow on the surface: it needs light.",
                  watering: "Water in the morning at the base.", companions: "Loves tomatoes.",
                  in_the_kitchen: "Tear the leaves, don't chop them.",
                  problems: "Black leaves after cold nights: bring it in below 10 °C.",
                  preserving: "Freeze it as pesto in an ice cube tray.")
  end
  let(:planting) { create(:planting, plan: plan, crop: basil, variety: "Genovese", stage: "growing", area_m2: 0.6) }

  it "sends visitors to the login page" do
    get planting_path(planting)

    expect(response).to redirect_to(new_user_session_path)
  end

  context "when logged in" do
    before { sign_in user }

    describe "GET /plantings/:id" do
      it "shows the crop with its stage, guidance and next tasks" do
        create(:task, plan: plan, planting: planting, title: "Water the basil", due_on: Date.today)

        get planting_path(planting)

        expect(response).to have_http_status(:ok)
        expect(response.body).to include("Genovese Basil", "Balcony herbs", "Growing")
        expect(response.body).to include("Black leaves after cold nights", "Pick once it has 3–4 pairs of leaves.")
        expect(response.body).to include("Water the basil", "Log harvest")
      end

      it "has a big photo and Log harvest top right" do
        get planting_path(planting)

        expect(response.body).not_to include("sm-hero--short")
        header = response.body[%r{<div class="sm-screen-head">.*?</h1>.*?</a>}m]
        expect(header).to include("Genovese Basil", new_harvest_path(planting_id: planting.id), "sm-btn--pop")
      end

      # Like the other screens: a summary on the side (left on laptops, first on phones), the rest in the main column
      it "puts About and Progress on the side, next steps and the guide in the main column" do
        create(:task, plan: plan, planting: planting, title: "Water the basil", due_on: Date.today)

        get planting_path(planting)

        side = response.body[/<div class="sm-split__side">.*?<div class="sm-split__main">/m]
        main = response.body[/<div class="sm-split__main">.*/m]
        expect(side).to include("About basil", "Progress", "This season")
        expect(main).to include("Next steps", "How much to plant", "Growing guide")
        expect(main.index("Next steps")).to be < main.index("Growing guide")
      end

      it "tells where the crop comes from, its story and the key facts in the About card" do
        get planting_path(planting)

        about = response.body[%r{About basil</h2>.*?</section>}m]
        expect(about).to include("Tropical Asia and India", "Basil comes from tropical Asia.", "sm-facts",
                                 "First harvest", "Expected harvest", "≈ 600 g", "Sun")
      end

      # Planted 30 days ago, first harvest in 50 days (factory): the donut counts the days
      it "counts the days to the first harvest in the donut, with the stage update folded away" do
        get planting_path(planting)

        progress = response.body[%r{Progress</h2>.*?</section>}m]
        expect(progress).to include("sm-donut", ">50<", "days to go", "of 80 days", "Growing")
        expect(progress).to match(%r{<details[^>]*>\s*<summary[^>]*>Update the stage</summary>.*sm-timeline--compact}m)
      end

      # Like Impact's "This season", for this one crop
      it "sums up this crop's impact: picked, money, CO₂ and plastic against what it should give" do
        create(:harvest, planting: planting, weight_g: 200)

        get planting_path(planting)

        season = response.body[%r{This season</h2>.*?</section>}m]
        expect(season).to include("sm-facts", "Picked", "200 g", "of ≈ 0.6 kg expected", "Saved on groceries",
                                  "CO₂ saved", "Plastic avoided")
        expect(response.body.index("This season")).to be > response.body.index("Progress")
      end

      # A page to really learn the crop: each kind of advice with its own icon and label
      it "teaches the whole crop in the growing guide" do
        get planting_path(planting)

        guide = response.body[%r{Growing guide</h2>.*?</section>}m]
        expect(guide).to include("sm-guide", "How to sow", "Sow on the surface: it needs light.",
                                 "Watering", "Water in the morning at the base.",
                                 "Watch out for", "Black leaves after cold nights: bring it in below 10 °C.",
                                 "Ready to pick when", "Pick once it has 3–4 pairs of leaves.",
                                 "Good neighbours", "Loves tomatoes.",
                                 "In the kitchen", "Tear the leaves, don&#39;t chop them.",
                                 "How to keep it", "Freeze it as pesto in an ice cube tray.")
        # The tip lives inside the sections now, not as a separate row
        expect(guide).not_to include("Soilmate&#39;s tip")
      end

      it "keeps the growth timeline compact" do
        get planting_path(planting)

        expect(response.body).to include("sm-timeline--compact")
      end

      it "starts with what to do next, open" do
        create(:task, plan: plan, planting: planting, title: "Water the basil", due_on: Date.today)

        get planting_path(planting)

        steps = response.body[%r{Next steps</h2>.*?</section>}m]
        expect(steps).to include("1 task", "Water the basil")
      end

      # Same task cards as on Today: kind of task, and the guide folded inside the card
      # A simple list like "Coming up" on My Space; each row opens to show the steps
      it "shows next steps as compact rows with the kind of task, that open to show the steps" do
        task = create(:task, plan: plan, planting: planting, kind: "watering", title: "Water the basil",
                             due_on: Date.today)
        create(:guide_step, task: task, title: "Feel the soil")

        get planting_path(planting)

        row = response.body[%r{<details class="sm-task-row.*?</details>}m]
        expect(row).to include("sm-task-row__icon--watering", "Water the basil", "Today", "Feel the soil",
                               "Mark as done", %(action="#{task_path(task)}"))
      end

      it "says how much to plant: plants, spacing and packets" do
        basil.update!(spacing_cm: 20, start_with: "seeds", seeds_per_packet: 300)

        get planting_path(planting)

        expect(response.body).to include("How much to plant", "About 15 plants, 20 cm apart", "1 packet")
      end

      # Perennials (berries, rhubarb, most herbs) give a harvest every year
      it "says when a crop comes back every year" do
        basil.update!(perennial: true)

        get planting_path(planting)

        expect(response.body).to include("Comes back every year")
      end

      it "says when each next step is due" do
        create(:task, plan: plan, planting: planting, title: "Water the basil", due_on: Date.today)
        create(:task, plan: plan, planting: planting, title: "Feed the basil", due_on: Date.today + 1)

        get planting_path(planting)

        expect(response.body).to match(/Water the basil.*Today.*Feed the basil.*Tomorrow/m)
      end

      it "has a way back to all my crops and a neon Log harvest button" do
        get planting_path(planting)

        expect(response.body).to include(space_path(plan.space), "All my crops")
        harvest_link = Regexp.escape(new_harvest_path(planting_id: planting.id))
        big_button = /<a (?=[^>]*sm-btn--pop)(?=[^>]*href="#{harvest_link}")/
        expect(response.body).to match(big_button)
      end

      it "lets the floating AI button ask about this crop, instead of a button in the page" do
        get planting_path(planting)

        fab_form = response.body[%r{<form[^>]*action="#{chats_path}"[^>]*>.*?</form>}m]
        expect(fab_form).to include(%(name="planting_id"), %(value="#{planting.id}"), "Ask Soilmate about Basil")
        expect(response.body.scan(%(action="#{chats_path}")).size).to eq(1)
      end

      it "does not show someone else's planting" do
        get planting_path(create(:planting))

        expect(response).to redirect_to(root_path)
      end
    end

    describe "PATCH /plantings/:id" do
      it "moves the planting to another stage" do
        patch planting_path(planting), params: { planting: { stage: "harvesting" } }

        expect(planting.reload).to be_harvesting
        expect(response).to redirect_to(planting_path(planting))
      end

      it "ignores an unknown stage" do
        patch planting_path(planting), params: { planting: { stage: "flying" } }

        expect(planting.reload).to be_growing
        expect(flash[:alert]).to be_present
      end

      it "does not change someone else's planting" do
        other = create(:planting, stage: "growing")

        patch planting_path(other), params: { planting: { stage: "done" } }

        expect(other.reload).to be_growing
      end
    end
  end

  # Cress on a Berlin balcony in December: tell the beginner to keep it inside
  it "says when the crop has to grow indoors for now" do
    sign_in user
    cress = create(:crop, name: "Garden Cress", sow_from_month: nil, sow_to_month: nil)
    tray = create(:planting, plan: plan, crop: cress, stage: "seedling")

    travel_to(Date.new(2026, 12, 3)) { get planting_path(tray) }

    expect(response.body).to include("Grow it indoors for now", "Indoors for now", "bright windowsill")
  end
end
