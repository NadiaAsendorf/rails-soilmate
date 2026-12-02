require "rails_helper"

RSpec.describe "Profile", type: :request do
  let(:user) { create(:user, first_name: "Elena", weekly_minutes: 25, care_style: "daily_ritual") }

  before { sign_in user }

  describe "GET /profile/edit" do
    it "shows everything Soilmate uses to plan for me" do
      get edit_profile_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("What Soilmate knows about you", "Elena")
      expect(response.body).to include("user[weekly_minutes]", "user[care_style]", "user[food_preferences]",
                                       "user[household_adults]", "user[household_kids]")
    end

    # Everything about the user lives on this one page (there is no separate Account page)
    it "also has the Security, Spaces and Account sections" do
      get edit_profile_path

      expect(response.body).to include("Security", "user[current_password]", "Spaces", "Log out", "Delete account")
    end

    it "lists my spaces with a link to add a new one" do
      space = create(:space, user: user, name: "Sunny balcony")

      get edit_profile_path

      expect(response.body).to include("Sunny balcony", space_path(space), new_space_path)
    end
  end

  # The old Devise account page now lives inside the profile
  describe "GET /users/edit" do
    it "sends me to the profile page" do
      get edit_user_registration_path

      expect(response).to redirect_to(edit_profile_path)
    end
  end

  describe "Security section (PUT /users)" do
    it "changes my email when I give my current password, then goes back to the profile" do
      put user_registration_path, params: { user: { email: "new@example.com", current_password: "Soilmate123!" } }

      expect(user.reload.email).to eq("new@example.com")
      expect(response).to redirect_to(edit_profile_path)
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
    it "saves my weekly time and care style" do
      patch profile_path, params: { user: { weekly_minutes: 45, care_style: "weekend_batch", first_name: "Lena" } }

      expect(user.reload).to have_attributes(weekly_minutes: 45, care_style: "weekend_batch", first_name: "Lena")
      expect(response).to redirect_to(edit_profile_path)
    end

    it "shows what's wrong when a value isn't valid" do
      patch profile_path, params: { user: { weekly_minutes: 0 } }

      expect(user.reload.weekly_minutes).to eq(25)
      expect(response).to have_http_status(:unprocessable_entity)
      expect(response.body).to include("must be greater than 0")
    end
  end
end
