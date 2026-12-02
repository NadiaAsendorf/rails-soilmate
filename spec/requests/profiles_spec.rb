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
