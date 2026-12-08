require "rails_helper"

RSpec.describe ScreensHelper, type: :helper do
  describe "#crop_photo" do
    it "uses the crop's own photo when the file exists" do
      crop = build(:crop, name: "Basil")
      allow(File).to receive(:exist?).and_call_original
      allow(File).to receive(:exist?).with(Rails.root.join("app/assets/images/crops/basil.jpg")).and_return(true)

      expect(helper.crop_photo(crop)).to eq("crops/basil.jpg")
    end

    it "also finds .jpeg, .png and .webp photos" do
      crop = build(:crop, name: "Rocket")
      allow(File).to receive(:exist?).and_call_original
      allow(File).to receive(:exist?).with(Rails.root.join("app/assets/images/crops/rocket.jpeg")).and_return(true)

      expect(helper.crop_photo(crop)).to eq("crops/rocket.jpeg")
    end

    # Crops the AI added get a photo painted by the AI (CropPhotoPainter), saved with Active Storage
    it "uses the AI photo of a crop the AI added, when there is no photo file" do
      crop = create(:crop, :from_ai, name: "Jambu") # no file in app/assets/images/crops/
      crop.photo.attach(io: StringIO.new("png"), filename: "jambu.png", content_type: "image/png")

      expect(helper.crop_photo(crop)).to start_with("/rails/active_storage/").and end_with("jambu.png")
    end

    it "falls back to the forest photo until someone adds the file" do
      expect(helper.crop_photo(build(:crop, name: "Moon Melon"))).to eq("forest.jpg")
    end
  end

  describe "#relative_day" do
    let(:today) { Date.new(2027, 5, 12) } # a Wednesday

    it "names days close to today, past and future" do
      expect(helper.relative_day(today, today: today)).to eq("Today")
      expect(helper.relative_day(today - 1, today: today)).to eq("Yesterday")
      expect(helper.relative_day(today + 1, today: today)).to eq("Tomorrow")
      expect(helper.relative_day(today + 3, today: today)).to eq("Saturday")
      expect(helper.relative_day(today - 3, today: today)).to eq("Sunday")
      expect(helper.relative_day(today + 20, today: today)).to eq("1 Jun")
    end
  end

  describe "#stage_pill" do
    it "colours each growth stage differently" do
      expect(helper.stage_pill("seedling")).to include("sm-pill--outline", "Seedling")
      expect(helper.stage_pill("growing")).to include("sm-pill", "Growing")
      expect(helper.stage_pill("fruiting")).to include("sm-pill--warn")
      expect(helper.stage_pill("harvesting")).to include("sm-pill--spark", "Ready to pick")
      expect(helper.stage_pill("done")).to include("sm-pill--solid", "Done")
    end
  end

  # The crop page's article: how much to plant first, then the guide in the order you grow it
  describe "#crop_article_sections" do
    let(:crop) { build(:crop, how_to_sow: "Sow thinly.", watering: "Keep moist.", problems: nil, watch_out: "Slugs.") }

    it "starts with how much to plant, then each guide text that is filled in" do
      quantity = { plants: 15, packets: 1, text: "About 15 plants, 20 cm apart: 1 packet." }

      sections = helper.crop_article_sections(crop, quantity)

      expect(sections.first).to eq(title: "How much to plant", text: "About 15 plants, 20 cm apart: 1 packet.")
      expect(sections.map { |section| section[:title] }).to include("How to sow", "Watering", "Watch out for")
      expect(sections.find { |section| section[:title] == "Watch out for" }[:text]).to eq("Slugs.")
    end

    it "skips how much to plant when it isn't known" do
      expect(helper.crop_article_sections(crop, nil).first[:title]).to eq("How to sow")
    end
  end
end
