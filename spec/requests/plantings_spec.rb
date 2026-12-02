require "rails_helper"

RSpec.describe "Plantings", type: :request do
  let(:user) { create(:user) }
  let(:plan) { create(:plan, space: create(:space, user: user), title: "Balcony herbs") }
  let(:basil) do
    create(:crop, name: "Basil", category: "herb",
                  watch_out: "Cold nights turn leaves black.",
                  ready_sign: "Pick once it has 3–4 pairs of leaves.",
                  care_tip: "Pinch off the top pair of leaves every week.")
  end
  let(:planting) { create(:planting, plan: plan, crop: basil, variety: "Genovese", stage: "growing") }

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

      it "lists next steps under day headings" do
        create(:task, plan: plan, planting: planting, title: "Water the basil", due_on: Date.today)
        create(:task, plan: plan, planting: planting, title: "Feed the basil", due_on: Date.today + 1)

        get planting_path(planting)

        expect(response.body).to match(/Today.*Water the basil.*Tomorrow.*Feed the basil/m)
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
