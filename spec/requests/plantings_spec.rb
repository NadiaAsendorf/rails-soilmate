require "rails_helper"

RSpec.describe "Plantings", type: :request do
  let(:user) { create(:user) }
  let(:plan) { create(:plan, space: create(:space, user: user), title: "Balcony herbs") }
  let(:basil) do
    create(:crop, name: "Basil", category: "herb",
                  watch_out: "Cold nights turn leaves black.",
                  ready_sign: "Pick once it has 3–4 pairs of leaves.",
                  care_tip: "Pinch off the top pair of leaves every week.",
                  story: "Basil comes from tropical Asia.", yield_g_per_m2: 1000)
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
        expect(response.body).to include("Cold nights turn leaves black.", "Pick once it has 3–4 pairs of leaves.",
                                         "Pinch off the top pair of leaves every week.")
        expect(response.body).to include("Water the basil", "Log harvest")
      end

      it "reads like an article: big photo, one reading column, Log harvest top right" do
        get planting_path(planting)

        expect(response.body).not_to include("sm-hero--short")
        expect(response.body).to include("sm-sheet--narrow")
        header = response.body[%r{<div class="sm-screen-head">.*?</h1>.*?</a>}m]
        expect(header).to include("Genovese Basil", new_harvest_path(planting_id: planting.id), "sm-btn--pop")
      end

      it "tells the crop's story and tags how much it should give" do
        get planting_path(planting)

        expect(response.body).to include("About basil", "Basil comes from tropical Asia.")
        expect(response.body).to include("Expected harvest", "≈ 600 g")
      end

      # One clear order: what to do, how it's going, the facts, how much to plant, the guide, the story
      it "reads top to bottom as: next steps, progress, at a glance, growing guide, about" do
        create(:task, plan: plan, planting: planting, title: "Water the basil", due_on: Date.today)

        get planting_path(planting)

        body = response.body
        order = ["Next steps", "Progress", "At a glance", "Growing guide", "About basil"].map do |text|
          body.index(text)
        end
        expect(order).to eq(order.compact.sort)
        expect(order).to all(be_present)
      end

      it "gathers the facts in one list with icons, like My Space and Impact" do
        get planting_path(planting)

        glance = response.body[%r{At a glance.*?</dl>}m]
        expect(glance).to include("sm-facts", "First harvest", "Expected harvest", "Sun")
      end

      it "puts growth and harvest together in one Progress card" do
        get planting_path(planting)

        progress = response.body[%r{Progress</h2>.*?</section>}m]
        expect(progress).to include("sm-timeline--compact", "Harvested", "0 g of ≈ 0.6 kg")
      end

      # What to watch out for, when it's ready and the tip are different kinds of advice: say so
      it "explains the guide in one card, each kind of advice with its own icon and label" do
        get planting_path(planting)

        guide = response.body[%r{Growing guide</h2>.*?</section>}m]
        expect(guide).to include("sm-guide", "Watch out for", "Cold nights turn leaves black.",
                                 "Ready to pick when", "Pick once it has 3–4 pairs of leaves.",
                                 "Soilmate&#39;s tip", "Pinch off the top pair of leaves every week.")
      end

      it "folds the story at the end, as something nice to know" do
        get planting_path(planting)

        expect(response.body).to match(/<details class="sm-card sm-expand"[^>]*>\s*<summary[^>]*>.*?About basil/m)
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
end
