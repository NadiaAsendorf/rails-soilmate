require "rails_helper"

RSpec.describe PlanningInstructions do
  let(:space) { create(:space, name: "Berlin Balcony", area_m2: 6) }
  let(:candidates) { [build(:crop, name: "Tomato"), build(:crop, name: "Lettuce")] }

  subject(:text) { described_class.new(space, candidates, max_crops: 5).to_s }

  it "limits the AI to the crops that fit, the number of crops and the space area" do
    expect(text).to include("Use ONLY these crops", "Tomato, Lettuce", "1 to 5 crops", "must not exceed 6 m²")
  end

  it "asks for a plain-text reply that ends with approve or change" do
    expect(text).to include("no Markdown", "approve the plan or change something")
  end

  it "includes the gardener's context" do
    expect(text).to include("Berlin Balcony")
  end

  # So the AI can suggest berries or rhubarb for a garden that wants a harvest every year
  it "says which crops come back every year" do
    candidates << build(:crop, name: "Raspberries", perennial: true)

    expect(text).to include("Perennials (they come back and give a harvest every year): Raspberries")
  end

  it "keeps tray crops small" do
    candidates << build(:crop, name: "Pea Shoots", max_area_m2: 0.25)

    expect(text).to include("Pea Shoots at most 0.25 m²")
  end

  # "Change my plan": the AI must know what's already growing, or it suggests crops that are there
  it "names the crops growing in the current plan and asks to keep them when adding" do
    growing = [build(:planting, crop: build(:crop, name: "Pea Shoots"), area_m2: 0.25,
                                stage: "seedling", stage_chosen: true),
               build(:planting, crop: build(:crop, name: "Garlic"), area_m2: 1, stage: "growing", stage_chosen: true)]
    text = described_class.new(space, candidates, max_crops: 5, notes: { growing: growing }).to_s

    expect(text).to include("growing now: Pea Shoots (0.25 m², seedling), Garlic (1.0 m², growing)",
                            "keep all of these", "NOT in this list")
  end

  it "doesn't mention a current plan when there is none" do
    expect(text).not_to include("growing now")
  end

  # Food the gardener likes that can't go in now: the reply should say so, and when it can
  it "names liked crops that don't fit now, with the reason, and asks to mention them" do
    liked_later = [[build(:crop, name: "Cherry Tomato"), "plant Mar–Jun"]]
    text = described_class.new(space, candidates, max_crops: 5, notes: { liked_later: liked_later }).to_s

    expect(text).to include("Cherry Tomato (plant Mar–Jun)", "took their wishes into account")
  end

  it "answers questions without a new plan, using the shopping list" do
    list = { plants: [{ name: "Basil", amount: "1 packet of seeds", note: nil }],
             supplies: [{ name: "Watering can", amount: "1", note: "with a fine rose" }] }

    text = described_class.new(space, candidates, max_crops: 5, notes: { shopping_list: list }).to_s

    expect(text).to include("new_plan to false", "Basil: 1 packet of seeds", "Watering can: 1 (with a fine rose)")
  end
end
