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

    # A donut for picked vs expected, and the savings as icon rows like on My Space
    it "shows the share picked as a donut chart and the savings with icons" do
      create(:harvest, planting: create(:planting, plan: plan, crop: basil), weight_g: 4000)

      get impact_path

      expect(response.body).to include("sm-donut", "10%", 'aria-label="10% of the expected harvest picked"')
      expect(response.body).to include("sm-facts", "CO₂ saved", "Saved on groceries", "Plastic avoided")
    end

    # Two cards: what was picked (the donut), then what it saved in its own "Your impact" card
    it "shows the savings in their own Your impact card, apart from the harvest" do
      create(:harvest, planting: create(:planting, plan: plan, crop: basil), weight_g: 4000)

      get impact_path

      cards = response.body.scan(%r{<section class="sm-card[^"]*">.*?</section>}m)
      season = cards.find { |card| card.include?(">This season<") }
      impact = cards.find { |card| card.include?(">Your impact<") }
      expect(season).to include("sm-donut")
      expect(season).not_to include("CO₂ saved")
      expect(impact).to include("Saved on groceries", "Plastic avoided")
      expect(response.body.index(">This season<")).to be < response.body.index(">Your impact<")
    end

    # CO₂ is the headline saving, so it has a small card of its own
    it "shows the CO₂ saved in its own card" do
      create(:harvest, planting: create(:planting, plan: plan, crop: basil), weight_g: 4000)

      get impact_path

      cards = response.body.scan(%r{<section class="sm-card[^"]*">.*?</section>}m)
      co2 = cards.find { |card| card.include?(">CO₂ saved<") }
      expect(co2).to include("expected this season")
      expect(co2).not_to include("Saved on groceries", "Plastic avoided")
      expect(cards.find { |card| card.include?(">Your impact<") }).not_to include("CO₂ saved")
    end

    it "charts the harvest month by month" do
      create(:harvest, planting: create(:planting, plan: plan, crop: basil), weight_g: 600, harvested_on: Date.today)

      get impact_path

      expect(response.body).to include("Monthly Kitchen Harvest", Date.today.strftime("%b"))
      expect(response.body).not_to include("Weekly Kitchen Harvest", "This Wk")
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

    it "shows each harvest with its crop's photo and buttons to edit or delete it" do
      harvest = create(:harvest, planting: create(:planting, plan: plan, crop: basil), weight_g: 120)

      get impact_path

      expect(response.body).to match(%r{<img [^>]*src="/assets/crops/basil-[0-9a-f]+\.jpg"})
      expect(response.body).to include(edit_harvest_path(harvest), %(action="#{harvest_path(harvest)}"),
                                       'aria-label="Edit harvest"', 'aria-label="Delete harvest"')
    end

    it "opens the crop's page from a harvest's name" do
      basil_planting = create(:planting, plan: plan, crop: basil, variety: nil)
      create(:harvest, planting: basil_planting, weight_g: 120)

      get impact_path

      expect(response.body).to match(%r{<a [^>]*href="#{planting_path(basil_planting)}"[^>]*>Basil</a>})
    end

    it "has Log harvest at the top" do
      create(:planting, plan: plan)

      get impact_path

      header = response.body[/<div class="sm-screen-head">.*?<div class="sm-stack/m]
      expect(header).to include(new_harvest_path, "sm-btn--pop", "Log harvest")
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
