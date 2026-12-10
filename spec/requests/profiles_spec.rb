require "rails_helper"

RSpec.describe "Profile", type: :request do
  let(:user) { create(:user, first_name: "Elena", weekly_minutes: 25, care_style: "daily_ritual") }

  before { sign_in user }

  # The profile opens read-only; the pencil leads to the form
  describe "GET /profile" do
    it "shows what Soilmate knows about me, without form fields, and a way to edit it" do
      user.update!(food_preferences: "tomatoes, basil", household_adults: 2)

      get profile_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("What Soilmate knows about you", "Elena", "tomatoes, basil",
                                       "Daily ritual", user.email, edit_profile_path)
      # No minutes a week: the plan isn't asked to fit a time
      expect(response.body).not_to include("25 min a week", "Time for your plants", "weekly dedication")
      expect(response.body).not_to include("user[weekly_minutes]", "user[current_password]")
    end

    # Spaces have their own page now (My spaces, in the avatar menu)
    it "has the Account section, but no Spaces section" do
      create(:space, user: user, name: "Sunny balcony")

      get profile_path

      expect(response.body).to include("Log out", "Delete account")
      expect(response.body).not_to include("Sunny balcony", new_space_path)
    end
  end

  describe "GET /profile/edit" do
    it "shows everything Soilmate uses to plan for me" do
      create(:crop, name: "Basil", category: "herb")
      get edit_profile_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("What Soilmate knows about you", "Elena")
      expect(response.body).to include("user[care_style]", "user[liked_crops][]",
                                       "user[other_food]", "user[household_adults]", "user[household_kids]")
      expect(response.body).not_to include("user[weekly_minutes]")
    end

    # Like onboarding, but with every crop Soilmate knows, by group, and a field for anything else
    it "offers every crop as a chip, with the ones I like ticked" do
      create(:crop, name: "Cherry Tomato")
      create(:crop, name: "Carrot", category: "veg")
      user.update!(food_preferences: "tomatoes, pumpkins")

      get edit_profile_path

      body = response.body
      expect(body).to include("Tomatoes, peppers &amp; co", "Roots &amp; onions", "Carrot", "Anything else?")
      expect(body).to match(/<input[^>]*value="Cherry Tomato"[^>]*checked/)
      expect(body).to match(/<input(?=[^>]*name="user\[other_food\]")(?=[^>]*value="pumpkins")/)
    end

    it "saves the ticked crops and the other food" do
      patch profile_path, params: { user: { liked_crops: ["", "Carrot"], other_food: "pumpkins" } }

      expect(user.reload.food_preferences).to eq("Carrot, pumpkins")
    end

    # Email and password are changed here too (there is no separate Account page)
    it "also has the Security section and a way back to the profile" do
      get edit_profile_path

      expect(response.body).to include("Security", "user[current_password]", "Back to profile", profile_path)
    end
  end

  # The old Devise account page now lives inside the profile
  describe "GET /users/edit" do
    it "sends me to the profile page" do
      get edit_user_registration_path

      expect(response).to redirect_to(profile_path)
    end
  end

  describe "Security section (PUT /users)" do
    it "changes my email when I give my current password, then goes back to the profile" do
      put user_registration_path, params: { user: { email: "new@example.com", current_password: "Soilmate123!" } }

      expect(user.reload.email).to eq("new@example.com")
      expect(response).to redirect_to(profile_path)
    end

    it "shows the error on the profile page when the current password is wrong" do
      put user_registration_path, params: { user: { email: "new@example.com", current_password: "wrong" } }

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("What Soilmate knows about you", "Current password is invalid")
      expect(response.body.scan("<main").size).to eq(1) # one page, not a page inside a page
      expect(user.reload.email).not_to eq("new@example.com")
    end
  end

  describe "PATCH /profile" do
    # The weekly time isn't on the profile any more (onboarding still asks it once)
    it "saves my care style, not the weekly time" do
      patch profile_path, params: { user: { weekly_minutes: 45, care_style: "weekend_batch", first_name: "Lena" } }

      expect(user.reload).to have_attributes(weekly_minutes: 25, care_style: "weekend_batch", first_name: "Lena")
      expect(response).to redirect_to(profile_path)
    end

    it "shows what's wrong when a value isn't valid" do
      patch profile_path, params: { user: { household_adults: -1 } }

      expect(user.reload.household_adults).not_to eq(-1)
      expect(response).to have_http_status(:unprocessable_entity)
      expect(response.body).to include("must be greater than or equal to 0")
    end
  end
end
