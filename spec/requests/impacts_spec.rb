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

    # Every metric together in one "This season" card: the donut, then CO₂, groceries and plastic
    it "puts all the impact numbers together in the This season card" do
      create(:harvest, planting: create(:planting, plan: plan, crop: basil), weight_g: 4000)

      get impact_path

      cards = response.body.scan(%r{<section class="sm-card[^"]*">.*?</section>}m)
      season = cards.find { |card| card.include?(">This season<") }
      expect(season).to include("sm-donut", "CO₂ saved", "Saved on groceries", "Plastic avoided")
      expect(response.body).not_to include(">Your impact<")
    end

    # With several spaces: the totals first, each space on its own in a fold below
    it "shows each space's numbers in a fold when I have several spaces" do
      plan.space.update!(name: "Balcony")
      rooftop = create(:plan, space: create(:space, user: user, name: "Rooftop"), estimated_harvest_g: 2000)
      create(:harvest, planting: create(:planting, plan: rooftop, crop: basil), weight_g: 500)

      get impact_path

      fold = response.body[%r{<details class="sm-fold">\s*<summary[^>]*>.*?Per space.*?</details>}m]
      expect(fold).to include("Balcony", "Rooftop", "0.5 kg", "of 2 kg expected")
    end

    it "has no per-space fold with one space" do
      plan

      get impact_path

      expect(response.body).not_to include("Per space")
    end

    # One white box, a hairline between rows (like the Missed list), money tag and edit buttons kept
    it "lists the recent pickings in one box with lines between them" do
      create(:harvest, planting: create(:planting, plan: plan, crop: basil), weight_g: 400)
      create(:harvest, planting: create(:planting, plan: plan, crop: basil), weight_g: 300)

      get impact_path

      box = response.body[%r{<section class="sm-card sm-card--list".*?</section>}m]
      expect(box.scan("sm-list-row\"").size).to eq(2)
      expect(box).to include("+€", 'aria-label="Edit harvest"', 'aria-label="Delete harvest"')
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
