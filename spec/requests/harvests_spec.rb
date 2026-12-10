require "rails_helper"

RSpec.describe "Harvests", type: :request do
  let(:user) { create(:user) }
  let(:plan) { create(:plan, space: create(:space, user: user)) }
  let(:planting) { create(:planting, plan: plan, crop: create(:crop, name: "Basil")) }
  let(:someone_elses_planting) { create(:planting) }

  it "sends visitors to the login page" do
    get new_harvest_path

    expect(response).to redirect_to(new_user_session_path)
  end

  context "when logged in" do
    before { sign_in user }

    describe "GET /harvests/new" do
      it "offers only my active plantings to choose from" do
        planting
        someone_elses_planting.crop.update!(name: "Not my kale")

        get new_harvest_path

        expect(response).to have_http_status(:ok)
        expect(response.body).to include("Basil")
        expect(response.body).not_to include("Not my kale")
      end

      # The browser stops a typo before it's sent: 100 kg is more than any one picking
      it "caps the weight field at 100 kg" do
        planting

        get new_harvest_path

        field = response.body[/<input[^>]*name="harvest\[weight_g\]"[^>]*>/]
        expect(field).to include('max="100000"')
      end

      it "goes back to My Space" do
        planting

        get new_harvest_path

        expect(response.body).to include(space_path(plan.space), "Back to My Space")
      end

      it "goes back to the crop's page when coming from it" do
        get new_harvest_path(planting_id: planting.id)

        expect(response.body).to include(planting_path(planting), "Back to Basil")
      end

      # With several spaces the same crop can grow in two places, so the list says which space
      it "groups the crops by space when I have several spaces" do
        plan.space.update!(name: "Berlin Balcony")
        planting
        rooftop_plan = create(:plan, space: create(:space, user: user, name: "Rooftop garden"))
        create(:planting, plan: rooftop_plan, crop: create(:crop, name: "Radish"))

        get new_harvest_path

        expect(response.body)
          .to match(/<optgroup label="Berlin Balcony">.*Basil.*<optgroup label="Rooftop garden">.*Radish/m)
      end

      it "keeps a simple list with one space" do
        planting

        get new_harvest_path

        expect(response.body).not_to include("<optgroup")
      end

      it "preselects the planting when coming from a crop card" do
        get new_harvest_path(planting_id: planting.id)

        expect(response.body).to include(%(<option selected="selected" value="#{planting.id}">))
      end
    end

    describe "POST /harvests" do
      let(:valid_params) do
        { harvest: { planting_id: planting.id, weight_g: 320, harvested_on: Date.today, note: "For pesto" } }
      end

      it "logs the harvest and shows my impact" do
        expect { post harvests_path, params: valid_params }.to change(Harvest, :count).by(1)

        expect(response).to redirect_to(space_path(plan.space))
        expect(flash[:celebrate_harvest]).to eq(Harvest.last.id) # My Space shows the thank-you
      end

      # A little party on My Space: the crop's own drawing, what the harvest saved and the season so far
      it "celebrates the harvest once, with what it saved (no gardener level)" do
        post harvests_path, params: valid_params
        follow_redirect!

        body = response.body
        dialog = body[%r{<dialog class="sm-celebration".*?</dialog>}m]
        expect(dialog).to include('data-controller="celebration"', "Congratulations!", "You just grew your own basil",
                                  "garden-plant-svg", "320 g of basil", "First harvest")
        expect(dialog).to match(/Picked.*Saved on groceries.*CO₂ avoided.*not driving.*Plastic avoided.*punnet/m)
        expect(dialog).to include("This season so far", "picked", "saved")
        expect(dialog).to include("Keep growing", "See my impact", impact_path)
        expect(dialog).not_to include("sm-celebration__planet")
        expect(body).not_to include("Level:", "sm-celebration__level", "to the next level")

        get space_path(plan.space)
        expect(response.body).not_to include('data-controller="celebration"')
      end

      # Log harvest sits on Today, the crop's page and My Space: each ends on My Space with the thank-you
      { "Today" => -> { root_path }, "a crop page" => -> { planting_path(planting) },
        "My Space" => -> { space_path(plan.space) } }.each do |entry, page|
        it "ends on My Space with the thank-you when logging from #{entry}" do
          planting # the crop exists before opening the page
          get instance_exec(&page)
          link = response.body[%r{href="(/harvests/new[^"]*)"}, 1]
          expect(link).to be_present

          get CGI.unescapeHTML(link)
          expect(response.body).to include('target="_top"') # the side panel's form leaves the panel

          post harvests_path, params: valid_params
          follow_redirect!

          expect(request.path).to eq(space_path(plan.space))
          expect(response.body).to include('<dialog class="sm-celebration"', "You just grew your own basil")
        end
      end

      it "shows the form again, without crashing, when the weight is absurdly big" do
        valid_params[:harvest][:weight_g] = "1000000000000000"

        expect { post harvests_path, params: valid_params }.not_to change(Harvest, :count)
        expect(response).to have_http_status(:unprocessable_entity)
        expect(response.body).to include("must be less than or equal to 100000")
      end

      it "shows the form again when the weight is missing" do
        valid_params[:harvest][:weight_g] = ""

        expect { post harvests_path, params: valid_params }.not_to change(Harvest, :count)
        expect(response).to have_http_status(:unprocessable_entity)
      end

      it "does not log a harvest on someone else's planting" do
        valid_params[:harvest][:planting_id] = someone_elses_planting.id

        expect { post harvests_path, params: valid_params }.not_to change(Harvest, :count)
        expect(response).to redirect_to(root_path)
      end
    end

    # Fix or remove a harvest from Impact's "Recent Basket Pickings"
    describe "editing and deleting a harvest" do
      let!(:harvest) { create(:harvest, planting: planting, weight_g: 120, harvested_on: Date.today) }

      it "shows the form with the current values" do
        get edit_harvest_path(harvest)

        expect(response).to have_http_status(:ok)
        expect(response.body).to include("Edit harvest", 'value="120"', impact_path)
      end

      it "saves the change and goes back to Impact" do
        patch harvest_path(harvest), params: { harvest: { weight_g: 150 } }

        expect(harvest.reload.weight_g).to eq(150)
        expect(response).to redirect_to(impact_path)
      end

      it "shows what's wrong" do
        patch harvest_path(harvest), params: { harvest: { weight_g: 0 } }

        expect(response).to have_http_status(:unprocessable_entity)
      end

      it "deletes it and goes back to Impact" do
        expect { delete harvest_path(harvest) }.to change(Harvest, :count).by(-1)
        expect(response).to redirect_to(impact_path)
      end

      it "doesn't let me change or delete someone else's harvest" do
        other = create(:harvest, weight_g: 99)

        patch harvest_path(other), params: { harvest: { weight_g: 1 } }
        expect(other.reload.weight_g).to eq(99)

        expect { delete harvest_path(other) }.not_to change(Harvest, :count)
        expect(response).to redirect_to(root_path)
      end
    end
  end

  # Laptops: Log harvest slides in from the right like the AI chat (side_panel_controller.js)
  describe "the slide-in panel" do
    before { sign_in user }

    it "wraps the harvest form in the side panel's frame, once" do
      planting

      get new_harvest_path

      expect(response.body.scan('<turbo-frame id="side_panel"').size).to eq(1)
      expect(response.body).to match(/<turbo-frame id="side_panel"[^>]*target="_top"/)
      expect(response.body).to include("harvest[weight_g]")
    end

    it "opens from the Log harvest buttons" do
      planting

      get today_path

      log = response.body[/<a[^>]*href="#{Regexp.escape(new_harvest_path)}"[^>]*>/]
      expect(log).to include("click-&gt;side-panel#open")
    end
  end
end
