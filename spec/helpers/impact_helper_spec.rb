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

  describe "#celebration_locals" do
    before { helper.extend(ScreensHelper, GardenPlantsHelper) } # grams_short, garden_family

    let(:celebration) do
      { crop_name: "Cherry Tomato", weight_g: 50, money_saved_cents: 80, co2_saved_g: 40, plastic_saved_g: 30,
        car_km: 0.3, punnets: 2, first: true,
        season: { harvest_g: 1250, money_saved_cents: 480, co2_saved_g: 1300, plastic_saved_g: 90 } }
    end

    it "congratulates with the crop's name, plural when you pick several, and its live garden drawing" do
      locals = helper.celebration_locals(celebration)

      expect(locals[:title]).to eq("You just grew your own cherry tomatoes")
      expect(locals[:drawing]).to include(svg: "tomato", fruit: :red)
      expect(locals[:badge]).to eq("First harvest!")
      expect(helper.celebration_locals(celebration.merge(crop_name: "Basil"))[:title])
        .to eq("You just grew your own basil")
    end

    it "lists what was picked, the money (with cents), the CO₂ with the car and the plastic with punnets" do
      items = helper.celebration_locals(celebration)[:items]

      expect(items.map do |item|
        item[:label]
      end).to eq(["Picked", "Saved on groceries", "CO₂ avoided", "Plastic avoided"])
      expect(items.map { |item| item[:value] }).to eq(["50 g of cherry tomatoes", "€0.80", "≈ 40 g", "≈ 30 g"])
      expect(items[2][:note]).to eq("like not driving 0.3 km")
      expect(items[3][:note]).to eq("about 2 plastic punnets")
    end

    it "sums up this season so far" do
      expect(helper.celebration_locals(celebration)[:season])
        .to eq("1.3 kg picked · €4.80 saved · 1.3 kg CO₂ avoided")
    end
  end

  describe "#harvest_crop_noun" do
    it "uses the plural for crops you pick several of, and drops the extra words in brackets" do
      expect(helper.harvest_crop_noun("Cherry Tomato")).to eq("cherry tomatoes")
      expect(helper.harvest_crop_noun("Potato (grow bag)")).to eq("potatoes")
      expect(helper.harvest_crop_noun("Strawberries")).to eq("strawberries")
      expect(helper.harvest_crop_noun("Pak Choi")).to eq("pak choi")
    end
  end
end
