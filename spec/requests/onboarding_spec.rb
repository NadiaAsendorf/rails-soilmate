require "rails_helper"

# The onboarding modal shown right after sign up: 3 short, skippable steps
# (food, time, household) that fill in the user's profile.
RSpec.describe "Onboarding", type: :request do
  # A brand new user: nothing filled in yet
  let(:user) do
    create(:user, food_preferences: nil, weekly_minutes: nil, care_style: nil,
                  household_adults: nil, household_kids: nil)
  end

  describe "after sign up" do
    it "sends the new user to the first onboarding step" do
      post user_registration_path, params: {
        user: { first_name: "Ana", email: "new@example.com",
                password: "Soilmate123!", password_confirmation: "Soilmate123!" }
      }

      expect(response).to redirect_to(onboarding_path("food"))
    end
  end

  context "when logged in" do
    before { sign_in user }

    # The progress bar grows from the previous step to this one (CSS animation, pages/_onboarding.scss)
    it "starts the progress bar where the previous step left it" do
      get onboarding_path("time") # step 2 of 5: from 20% to 40%

      expect(response.body).to include("--sm-progress-from: 20%")
      expect(response.body).to match(/sm-progress__fill" style="width: 40%"/)
    end

    # Each step shows where you are and lets you skip it
    it "shows a step with its progress and a Skip option" do
      get onboarding_path("time")

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Step 2 of 5", "Skip", onboarding_path("household"))
    end

    it "saves the chosen food tags and goes to the next step" do
      patch onboarding_path("food"), params: { user: { food_tags: ["", "tomatoes", "herbs"] } }

      expect(user.reload.food_preferences).to eq("tomatoes, herbs")
      expect(response).to redirect_to(onboarding_path("time"))
    end

    it "saves the time and care style" do
      patch onboarding_path("time"), params: { user: { weekly_minutes: 60, care_style: "weekend_batch" } }

      expect(user.reload).to have_attributes(weekly_minutes: 60, care_style: "weekend_batch")
    end

    it "saves the household and goes to the space step" do
      patch onboarding_path("household"), params: { user: { household_adults: 2, household_kids: 1 } }

      expect(user.reload).to have_attributes(household_adults: 2, household_kids: 1)
      expect(response).to redirect_to(onboarding_path("space"))
    end

    describe "space step" do
      let(:space_params) do
        { name: "Sunny balcony", kind: "balcony", city: "Lisbon, Portugal", latitude: 38.7, longitude: -9.1,
          area_m2: 4, sun_hours_per_day: 6, orientation: "south" }
      end

      it "creates the user's first space and goes to the photo step" do
        patch onboarding_path("space"), params: { space: space_params }

        expect(user.spaces.last).to have_attributes(name: "Sunny balcony", city: "Lisbon, Portugal",
                                                    latitude: 38.7, longitude: -9.1, orientation: "south")
        expect(response).to redirect_to(onboarding_path("photo"))
      end

      it "asks what the plants grow in and saves it" do
        get onboarding_path("space")
        expect(response.body).to include("space[growing_methods][]", "Raised bed", "Windowsill (indoors)")

        patch onboarding_path("space"), params: { space: space_params.merge(growing_methods: %w[raised_bed pots]) }

        expect(user.spaces.last.growing_methods).to eq(%w[raised_bed pots]) # several at once
      end

      # A second visit edits the same space instead of creating another one
      it "updates the space when the user already has one" do
        space = create(:space, user: user, name: "Old name")

        patch onboarding_path("space"), params: { space: space_params }

        expect(space.reload.name).to eq("Sunny balcony")
        expect(user.spaces.count).to eq(1)
      end

      it "shows the errors when required answers are missing" do
        patch onboarding_path("space"), params: { space: { name: "", city: "", kind: "balcony" } }

        expect(response).to have_http_status(:unprocessable_content)
        expect(user.spaces.count).to eq(0)
      end

      # Without a space there is nothing to photograph, so skipping ends the onboarding
      it "skips the photo step when the user has no space" do
        get onboarding_path("space")

        expect(response.body).not_to include(onboarding_path("photo"))
        expect(response.body).to include(new_space_path)
      end
    end

    describe "photo step" do
      let!(:space) { create(:space, user: user) }

      # Upload area: pick a file, or open the phone camera (capture="environment" = back camera)
      it "offers to upload a photo or open the camera" do
        get onboarding_path("photo")

        expect(response.body).to include("Tap to upload photo", "Open camera", 'capture="environment"')
      end

      # Coming back to the step shows the photo already saved
      it "shows the saved photo and offers to choose another one" do
        space.photo.attach(fixture_file_upload("space.jpg", "image/jpeg"))

        get onboarding_path("photo")

        expect(response.body).to include("Tap to choose another photo", "space.jpg")
      end

      it "attaches the photo to the space and ends on Today" do
        patch onboarding_path("photo"), params: { space: { photo: fixture_file_upload("space.jpg", "image/jpeg") } }

        expect(space.reload.photo).to be_attached
        expect(response).to redirect_to(today_path)
      end

      it "refuses a file that is not an image" do
        patch onboarding_path("photo"), params: { space: { photo: fixture_file_upload("notes.txt", "text/plain") } }

        expect(response).to have_http_status(:unprocessable_content)
        expect(space.reload.photo).not_to be_attached
      end

      it "sends a user without a space to add one" do
        space.destroy

        get onboarding_path("photo")

        expect(response).to redirect_to(new_space_path)
      end
    end

    # Submitting with nothing chosen is fine: the step is optional
    it "accepts a step with nothing chosen" do
      patch onboarding_path("food")

      expect(response).to redirect_to(onboarding_path("time"))
    end

    it "does not exist for unknown steps" do
      get "/onboarding/unknown"

      expect(response).to have_http_status(:not_found)
    end
  end
end
