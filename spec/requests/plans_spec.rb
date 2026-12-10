require "rails_helper"

RSpec.describe "Plans", type: :request do
  let(:user) { create(:user) }
  let(:space) { create(:space, user: user, sun_hours_per_day: 6.5) }
  let(:plan) { create(:plan, space: space) }
  let(:someone_elses_plan) { create(:plan) }

  # A crop that fits any month, so the generator always finds something
  before { create(:crop, name: "Basil", sun_hours_min: 4, sow_from_month: 1, sow_to_month: 12) }

  context "when logged out" do
    it "sends visitors to the login page" do
      get plan_path(plan)

      expect(response).to redirect_to(new_user_session_path)
    end
  end

  context "when logged in" do
    before { sign_in user }

    describe "GET /plans" do
      it "lists only my own plans" do
        plan
        someone_elses_plan.update!(title: "Not mine")

        get plans_path

        expect(response).to have_http_status(:ok)
        expect(response.body).to include(plan.title)
        expect(response.body).not_to include("Not mine")
      end
    end

    describe "GET /plans (actions on each plan)" do
      # Rows in one box like Impact's pickings: the title opens it, icon buttons on the right
      it "offers to create a new plan, and to open, edit or delete each plan with icon buttons" do
        plan

        get plans_path

        expect(response.body).to include("New plan", new_plan_path)
        box = response.body[%r{<section class="sm-card sm-card--list".*?</section>}m]
        expect(box).to include(plan_path(plan), edit_plan_path(plan), 'aria-label="Edit plan"',
                               'aria-label="Delete plan"')
        expect(box).not_to match(/>\s*(Open|Edit|Delete)\s*</)
      end

      it "shows an active plan with the lime Active label" do
        plan

        get plans_path

        expect(response.body).to include("sm-pill--pop", ">Active<")
      end
    end

    describe "GET /plans/new (choose a space)" do
      it "goes straight to planning when I have one space" do
        space

        get new_plan_path

        expect(response).to redirect_to(new_space_plan_path(space))
      end

      it "lets me choose when I have several spaces" do
        space
        garden = create(:space, user: user, name: "Allotment", kind: "garden")
        create(:space, name: "Not my terrace")

        get new_plan_path

        expect(response).to have_http_status(:ok)
        expect(response.body).to include(new_space_plan_path(space), new_space_plan_path(garden))
        expect(response.body).not_to include("Not my terrace")
      end

      it "explains that a space is needed first" do
        get new_plan_path

        expect(response).to have_http_status(:ok)
        expect(response.body).to include("add a growing space first")
      end
    end

    describe "GET /spaces/:space_id/plans/new" do
      it "shows the page to generate a plan for my space" do
        get new_space_plan_path(space)

        expect(response).to have_http_status(:ok)
        expect(response.body).to include(space.name)
      end

      it "offers to plan together with Soilmate or to make a quick plan" do
        get new_space_plan_path(space)

        expect(response.body).to include("Plan with Soilmate", space_planning_chats_path(space))
        expect(response.body).to include("Quick plan", space_plans_path(space))
      end

      it "warns that the current active plan will be archived" do
        plan.update!(title: "Balcony garden")

        get new_space_plan_path(space)

        expect(response.body).to include("Balcony garden", "will be archived")
      end

      it "doesn't warn when the space has no active plan" do
        get new_space_plan_path(space)

        expect(response.body).not_to include("will be archived")
      end

      it "does not let me create a plan for someone else's space" do
        get new_space_plan_path(create(:space))

        expect(response).to redirect_to(root_path)
      end
    end

    describe "POST /spaces/:space_id/plans" do
      it "generates a plan and shows it" do
        expect { post space_plans_path(space) }.to change(Plan, :count).by(1)

        expect(response).to redirect_to(plan_path(Plan.last))
        expect(Plan.last.plantings.count).to eq(1)
      end

      it "shows the reason when no crop fits" do
        space.update!(sun_hours_per_day: 1)

        expect { post space_plans_path(space) }.not_to change(Plan, :count)
        expect(response).to have_http_status(:unprocessable_entity)
        expect(response.body).to include("No crops fit this space")
      end

      it "does not generate a plan for someone else's space" do
        expect { post space_plans_path(create(:space)) }.not_to change(Plan, :count)
        expect(response).to redirect_to(root_path)
      end
    end

    describe "GET /plans/:id" do
      it "shows my active plan on My Space, so there is one place for it" do
        get plan_path(plan)

        expect(response).to redirect_to(space_path(space))
      end

      it "shows an archived plan on its own page" do
        old_plan = create(:plan, space: space, status: "archived", title: "Last season")

        get plan_path(old_plan)

        expect(response).to have_http_status(:ok)
        expect(response.body).to include("Last season")
      end

      it "labels the numbers as estimates for one season and explains them" do
        plan.archived!
        get plan_path(plan)

        expect(response.body).to include("this season")
        expect(response.body).not_to include("of a year&#39;s veg", "for your household")
        expect(response.body).to include("How are these estimated?", "Poore &amp; Nemecek")
        expect(response.body).not_to include("a year</span>")
      end

      it "does not show someone else's plan" do
        get plan_path(someone_elses_plan)

        expect(response).to redirect_to(root_path)
      end
    end

    # A quick plan has no chat: Change my plan opens this form, with Save and Delete side by side
    describe "GET /plans/:id/edit" do
      it "has Save and Delete plan side by side" do
        get edit_plan_path(plan)

        actions = response.body[%r{<div class="sm-form-actions">.*</div>}m]
        expect(actions).to include('form="plan-form"', "Save", plan_path(plan), "Delete plan",
                                   'data-turbo-confirm="Delete this plan and all its tasks?"')
      end
    end

    describe "PATCH /plans/:id" do
      it "updates my plan" do
        patch plan_path(plan), params: { plan: { title: "Summer on the balcony" } }

        expect(response).to redirect_to(plan_path(plan))
        expect(plan.reload.title).to eq("Summer on the balcony")
      end

      it "refuses to re-activate an old plan while another plan is active" do
        old_plan = create(:plan, space: space, status: "archived", title: "Last season")
        plan

        patch plan_path(old_plan), params: { plan: { status: "active" } }

        expect(response).to have_http_status(:unprocessable_entity)
        expect(response.body).to include("already has an active plan")
        expect(old_plan.reload).to be_archived
      end

      it "shows the form again when the title is blank" do
        patch plan_path(plan), params: { plan: { title: "" } }

        expect(response).to have_http_status(:unprocessable_entity)
      end

      it "does not update someone else's plan" do
        patch plan_path(someone_elses_plan), params: { plan: { title: "Hacked" } }

        expect(someone_elses_plan.reload.title).not_to eq("Hacked")
      end
    end

    describe "DELETE /plans/:id" do
      it "deletes my plan" do
        plan

        expect { delete plan_path(plan) }.to change(Plan, :count).by(-1)
        expect(response).to redirect_to(plans_path)
      end

      it "does not delete someone else's plan" do
        someone_elses_plan

        expect { delete plan_path(someone_elses_plan) }.not_to change(Plan, :count)
      end
    end
  end
end
