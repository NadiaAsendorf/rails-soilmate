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
  let(:planting) do
    create(:planting, plan: plan, crop: basil, variety: "Genovese", stage: "growing",
                      stage_chosen: true, area_m2: 0.6)
  end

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

      # Calm like a blog post: one box of numbers on the side, the rest an article to read
      it "puts one About box on the side, next steps and the growing article in the main column" do
        create(:task, plan: plan, planting: planting, title: "Water the basil", due_on: Date.today)

        get planting_path(planting)

        side = response.body[/<div class="sm-split__side">.*?<div class="sm-split__main">/m]
        main = response.body[/<div class="sm-split__main">.*/m]
        expect(side).to include("About basil")
        expect(side).not_to include(">Progress<", ">This season<", "sm-key-facts")
        expect(main).to include("Next steps", "sm-article", "Growing basil", "How much to plant")
        expect(main.index("Next steps")).to be < main.index("Growing basil")
      end

      # Icon rows like the rest of the app (components/fact_list): calendar, space, sun, temperature
      it "has the key numbers in the About box as icon rows" do
        get planting_path(planting)

        about = response.body[%r{About basil</h2>.*?</section>}m]
        expect(about).to include("sm-facts__icon", "First harvest", "Space", "Sun", "Happy at")
        expect(about).not_to include("sm-key-facts", "sm-donut")
      end

      # Picked and expected side by side, with a bar: how much of this season's harvest is in
      it "shows the harvest picked out of the expected one, with a bar" do
        create(:harvest, planting: planting, weight_g: 200)

        get planting_path(planting)

        about = response.body[%r{About basil</h2>.*?</section>}m]
        harvest = about[%r{<div class="sm-facts__row[^"]*">(?:(?!</div>).)*Harvest.*?</div>}m]
        expect(harvest).to include("200 g", "of ≈ 600 g", "this season", 'aria-valuenow="33"')
        expect(about).not_to include("Expected harvest", ">Picked<")
      end

      # Planted 30 days ago, first harvest in 50 days (factory): a bar counts the days
      it "counts the days to the first harvest with a bar" do
        get planting_path(planting)

        about = response.body[%r{About basil</h2>.*?</section>}m]
        expect(about).to include("sm-progress", "50 days to go", "day 30 of 80")
      end

      # One dropdown at the top of the About box, instead of the folded stage buttons: the stages, then
      # how it's doing. It saves as soon as a choice is made (auto_submit_controller.js).
      it "changes the stage or the plant's health with a dropdown in the About box" do
        get planting_path(planting)

        about = response.body[%r{About basil</h2>.*?</section>}m]
        expect(about).to include('name="planting[status]"', 'data-action="change-&gt;auto-submit#submit"',
                                 ">Seedling<", ">Harvest-ready<", ">Has issues<", ">Died<")
        expect(about).to match(/<option selected="selected" value="growing">/)
        expect(about).not_to include("Update the stage", "sm-timeline")
      end

      # Nobody picked a stage: the page shows the one the days give, and the dropdown can go back to that
      it "shows the stage the days give, with Follow the days in the dropdown" do
        sprouting = create(:planting, plan: plan, crop: basil, planted_on: Date.today - 2,
                                      expected_harvest_on: Date.today + 10)

        get planting_path(sprouting)

        expect(response.body).to include("Growing · day 2 of 12", ">Follow the days (automatic)<")
        expect(response.body).to match(/<option selected="selected" value="auto">/)
      end

      # Browsers draw their own arrow in their own place: ours sits inside the field, centred, the same everywhere
      it "draws its own arrow inside the status field" do
        get planting_path(planting)

        field = response.body[%r{<span class="sm-select">.*?</span>\s*</span>}m]
        expect(field).to include('class="sm-status-select"', "sm-select__arrow")
      end

      # A page to really learn the crop, read like an article: a heading and a paragraph each
      it "teaches the whole crop in the growing article" do
        get planting_path(planting)

        article = response.body[%r{<article class="sm-card sm-article">.*?</article>}m]
        expect(article).to include("Tropical Asia and India", "Basil comes from tropical Asia.",
                                   "How to sow", "Sow on the surface: it needs light.",
                                   "Watering", "Water in the morning at the base.",
                                   "Watch out for", "Black leaves after cold nights: bring it in below 10 °C.",
                                   "Ready to pick when", "Pick once it has 3–4 pairs of leaves.",
                                   "Good neighbours", "Loves tomatoes.",
                                   "In the kitchen", "Tear the leaves, don&#39;t chop them.",
                                   "How to keep it", "Freeze it as pesto in an ice cube tray.")
        expect(article).to include("sm-learning") # the guide is a learning path (see below)
      end

      # The growing guide is a learning path: "Got it" on each lesson, a bar, a badge at the end
      describe "the learning path" do
        it "shows how many lessons are learned, the next one open, and a Got it button on each" do
          planting.learn!("quantity")

          get planting_path(planting)

          path = response.body[%r{<div class="sm-learning" id="learning-path">.*?</ol>}m]
          expect(path).to include("1 of 8 lessons", 'id="lesson-sow"')
          expect(path).to match(/<li id="lesson-quantity" class="sm-lesson sm-lesson--done">/)
          # The next lesson to learn is highlighted; every lesson stays open (nothing folds)
          expect(path).to match(/<li id="lesson-sow" class="sm-lesson sm-lesson--current">/)
          expect(path).not_to include("<details", "Up next") # the lime border and button are enough
          expect(path).to include(%(action="#{planting_lesson_path(planting, 'sow')}"), "Got it")
          expect(path).not_to include(%(action="#{planting_lesson_path(planting, 'quantity')}"))
        end

        # Got it: sprouts rain down the screen (sprout_rain_controller.js) and the page reloads in place
        it "rains sprouts on Got it and keeps the scroll position when the page reloads" do
          get planting_path(planting)

          got_it = response.body[/<form[^>]*action="#{planting_lesson_path(planting, 'quantity')}"[^>]*>/]
          expect(got_it).to include('data-controller="sprout-rain"', "submit-&gt;sprout-rain#rain")
          expect(response.body).to include('<meta name="turbo-refresh-method" content="morph">',
                                           '<meta name="turbo-refresh-scroll" content="preserve">')
        end

        it "shows the expert badge once every lesson is learned" do
          planting.update!(learned_lessons: Planting::LESSONS)

          get planting_path(planting)

          expect(response.body).to include("Basil expert", "8 of 8 lessons")
          expect(response.body).not_to include("Got it")
        end
      end

      it "says when the plant has issues, with a way to ask Soilmate about it" do
        planting.update!(status: "struggling")

        get planting_path(planting)

        expect(response.body).to include("Has issues", "Ask Soilmate", chats_path(planting_id: planting.id))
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

      it "moves the planting to another stage from the dropdown" do
        patch planting_path(planting), params: { planting: { status: "fruiting" } }

        expect(planting.reload).to be_fruiting
        expect(response).to redirect_to(planting_path(planting))
      end

      # Something's wrong: straight to a chat about this plant, so Soilmate can help
      it "opens a chat about the plant when it has issues" do
        patch planting_path(planting), params: { planting: { status: "struggling" } }

        expect(planting.reload).to be_struggling
        chat = Chat.find_by(planting: planting)
        expect(response).to redirect_to(chat_path(chat))
      end

      # A funny "oh no", then something positive, once
      it "says goodbye kindly when the plant died" do
        patch planting_path(planting), params: { planting: { status: "died" } }

        expect(planting.reload).to be_died
        follow_redirect!
        expect(response.body).to include('data-controller="celebration"', "Oh no", "Every gardener loses plants")

        get planting_path(planting)
        expect(response.body).not_to include("Oh no")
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

    article = response.body[%r{<article class="sm-card sm-article">.*?</article>}m]
    expect(article).to include("Grow it indoors for now", "bright windowsill")
    expect(response.body).to include("Indoors for now")
  end
end
