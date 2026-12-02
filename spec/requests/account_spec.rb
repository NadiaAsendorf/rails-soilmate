require "rails_helper"

# The Account page (/users/edit) and the Profile form it posts to (/profile).
RSpec.describe "Account", type: :request do
  let(:user) { create(:user, first_name: "Ana") }

  before { sign_in user }

  describe "account page" do
    # The page is split into clear sections, one per topic
    it "shows the Profile, Security, Spaces and Account sections" do
      get edit_user_registration_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Profile", "Security", "Spaces", "Delete account")
    end

    # The Spaces section lists the user's spaces and lets them add one
    it "lists the user's spaces with a link to add a new one" do
      space = create(:space, user: user, name: "Sunny balcony")

      get edit_user_registration_path

      expect(response.body).to include("Sunny balcony", space_path(space), new_space_path)
    end
  end

  describe "profile form" do
    # Saving the profile does not need the current password
    it "updates the name and preferences without a password" do
      patch profile_path, params: {
        user: { first_name: "Bia", weekly_minutes: 45, household_adults: 2, household_kids: 1 }
      }, headers: { "HTTP_REFERER" => edit_user_registration_url }

      expect(response).to redirect_to(edit_user_registration_url)
      expect(user.reload).to have_attributes(first_name: "Bia", weekly_minutes: 45, household_adults: 2,
                                             household_kids: 1)
    end
  end
end
