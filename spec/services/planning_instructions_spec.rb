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
end
