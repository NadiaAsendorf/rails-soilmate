require "rails_helper"

RSpec.describe ImpactHelper, type: :helper do
  describe "#grams_as_kg" do
    it "shows grams as kilograms" do
      expect(helper.grams_as_kg(40_000)).to eq("40 kg")
      expect(helper.grams_as_kg(14_800)).to eq("14.8 kg")
    end

    it "shows nothing to measure as 0 kg" do
      expect(helper.grams_as_kg(nil)).to eq("0 kg")
    end
  end

  describe "#progress_percent" do
    it "shows how much of the expected amount is reached" do
      expect(helper.progress_percent(14_800, 40_000)).to eq(37)
    end

    it "stops at 100 when the harvest beats the plan" do
      expect(helper.progress_percent(50_000, 40_000)).to eq(100)
    end

    it "is 0 when nothing is expected yet" do
      expect(helper.progress_percent(500, 0)).to eq(0)
    end
  end

  describe "#cents_as_euros" do
    it "shows cents as euros" do
      expect(helper.cents_as_euros(20_000)).to eq("€200")
      expect(helper.cents_as_euros(340)).to eq("€3.40")
    end
  end

  # Impact's "This season" rows: CO₂, groceries and plastic, each against what's expected
  describe "#impact_fact_items" do
    let(:actual) { { harvest_g: 500, co2_saved_g: 300, money_saved_cents: 1250, plastic_saved_g: 40 } }
    let(:expected) { { harvest_g: 2000, co2_saved_g: 1200, money_saved_cents: 5000, plastic_saved_g: 150 } }

    it "lists the savings against what's expected" do
      items = helper.impact_fact_items(actual, expected)

      expect(items.map { |item| item[:label] }).to eq(["CO₂ saved", "Saved on groceries", "Plastic avoided"])
      expect(items.first).to include(value: "0.3 kg", note: "of 1.2 kg expected")
    end

    it "starts with the harvest when asked (each space on its own)" do
      items = helper.impact_fact_items(actual, expected, harvest: true)

      expect(items.first).to include(label: "Picked", value: "0.5 kg", note: "of 2 kg expected")
    end
  end
end
