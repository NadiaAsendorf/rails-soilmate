require "rails_helper"

RSpec.describe CropReviewsHelper, type: :helper do
  before { helper.extend(ScreensHelper, ImpactHelper) } # crop_photo, cents_as_euros

  describe "#crop_review_items" do
    it "turns crops waiting for review into plain values for components/crop_review" do
      ana = create(:user, first_name: "Ana")
      # Jambu has no photo file in app/assets/images/crops/, so it shows the forest photo
      crop = create(:crop, :from_ai, name: "Jambu", suggested_by: ana, category: "leafy",
                                     days_to_harvest: 60, sun_hours_min: 4, spacing_cm: 30, price_cents_per_kg: 800)
      create(:crop_region, crop: crop, region: create(:region, code: "BR", name: "Brazil"),
                           sow_from_month: 9, sow_to_month: 11, local_tip: "Sow when the rains start.")

      item = helper.crop_review_items([crop]).first

      expect(item).to include(id: crop.id, name: "Jambu", photo: "forest.jpg",
                              meta: "Suggested by Ana · Leafy", tips: ["Brazil: Sow when the rains start."])
      expect(item[:facts]).to include({ icon: :calendar, label: "Plant in Brazil (BR)", value: "Sep–Nov" },
                                      { icon: :clock, label: "First harvest", value: "60 days" },
                                      { icon: :sun, label: "Sun", value: "4 h a day" },
                                      { icon: :coin, label: "Price", value: "€8 / kg" })
    end

    # The same plant grows in several countries, each with its own months and tip
    it "lists every region the crop grows in, with its own months and tip" do
      crop = create(:crop, :from_ai, name: "Malabar Spinach")
      create(:crop_region, crop: crop, region: create(:region, code: "BR", name: "Brazil"),
                           sow_from_month: 9, sow_to_month: 3, local_tip: "Called bertalha.")
      create(:crop_region, crop: crop, region: create(:region, code: "IN", name: "India"),
                           sow_from_month: 6, sow_to_month: 8, local_tip: "Called poi; sow with the monsoon.")

      item = helper.crop_review_items([crop]).first

      expect(item[:facts].first(2)).to eq([{ icon: :calendar, label: "Plant in Brazil (BR)", value: "Sep–Mar" },
                                           { icon: :calendar, label: "Plant in India (IN)", value: "Jun–Aug" }])
      expect(item[:tips]).to eq(["Brazil: Called bertalha.", "India: Called poi; sow with the monsoon."])
    end

    it "says 'Any time' for local months that are open all year" do
      crop = create(:crop, :from_ai)
      create(:crop_region, crop: crop, region: create(:region, name: "Kenya", code: "KE"),
                           sow_from_month: nil, sow_to_month: nil)

      expect(helper.crop_review_items([crop]).first[:facts].first).to include(value: "Any time")
    end
  end
end
