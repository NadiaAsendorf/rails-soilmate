require "rails_helper"

RSpec.describe "Impact", type: :request do
  let(:user) { create(:user) }
  let(:plan) { create(:plan, space: create(:space, user: user), estimated_harvest_g: 40_000) }
  let(:basil) { create(:crop, name: "Basil", price_cents_per_kg: 4000) }

  it "sends visitors to the login page" do
    get impact_path

    expect(response).to redirect_to(new_user_session_path)
  end

  context "when logged in" do
    before { sign_in user }

    it "shows harvested so far against what my plans expect" do
      create(:harvest, planting: create(:planting, plan: plan, crop: basil), weight_g: 14_800)

      get impact_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("14.8 kg")
      expect(response.body).to include("of 40 kg expected")
    end

    it "calls the expected numbers estimates for this season and explains them" do
      plan
      get impact_path

      expect(response.body).to include("expected this season", "How are these estimated?")
      expect(response.body).not_to include("harvest a year")
    end

    it "lists my recent harvests with what they saved" do
      create(:harvest, planting: create(:planting, plan: plan, crop: basil), weight_g: 120, note: "Made pesto")

      get impact_path

      expect(response.body).to include("Made pesto")
      expect(response.body).to include("€4.80")
    end

    it "does not count other people's harvests" do
      create(:harvest, weight_g: 99_000)

      get impact_path

      expect(response.body).not_to include("99 kg")
    end

    it "keeps counting harvests from archived plans in the all-time totals" do
      old_plan = create(:plan, space: plan.space, status: "archived")
      create(:harvest, planting: create(:planting, plan: old_plan, crop: basil), weight_g: 2500)
      create(:harvest, planting: create(:planting, plan: plan, crop: basil), weight_g: 500)

      get impact_path

      expect(response.body).to include("All time", "3 kg")
    end

    it "leaves out archived plans" do
      plan.update!(status: "archived")

      get impact_path

      expect(response.body).not_to include("of 40 kg expected")
    end
  end
end
