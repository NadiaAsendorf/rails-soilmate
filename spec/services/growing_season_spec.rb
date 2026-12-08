require "rails_helper"

RSpec.describe GrowingSeason do
  # Planting windows are stored for the northern hemisphere outside the tropics
  let(:tomato) { build(:crop, sow_from_month: 4, sow_to_month: 6) }   # April–June
  let(:garlic) { build(:crop, sow_from_month: 10, sow_to_month: 3) }  # October–March (over New Year)
  let(:any_time) { build(:crop, sow_from_month: nil, sow_to_month: nil) }

  def season(latitude, date)
    described_class.new(latitude: latitude, date: date)
  end

  describe "northern hemisphere (Berlin)" do
    it "uses the planting window as stored" do
      expect(season(52.5, Date.new(2027, 5, 1)).plantable?(tomato)).to be(true)
      expect(season(52.5, Date.new(2027, 12, 1)).plantable?(tomato)).to be(false)
    end

    it "understands windows that run over New Year" do
      expect(season(52.5, Date.new(2027, 1, 15)).plantable?(garlic)).to be(true)
      expect(season(52.5, Date.new(2027, 7, 15)).plantable?(garlic)).to be(false)
    end
  end

  describe "southern hemisphere outside the tropics (Buenos Aires)" do
    it "shifts the seasons by six months: December there is like June in Berlin" do
      expect(season(-34.6, Date.new(2027, 12, 1)).plantable?(tomato)).to be(true)
      expect(season(-34.6, Date.new(2027, 5, 1)).plantable?(tomato)).to be(false)
    end
  end

  describe "the tropics (Rio de Janeiro, Singapore)" do
    it "has no cold season, so any month works" do
      expect(season(-22.9, Date.new(2027, 5, 1)).plantable?(tomato)).to be(true)
      expect(season(1.3, Date.new(2027, 12, 1)).plantable?(tomato)).to be(true)
    end

    it "knows it is tropical" do
      expect(season(-22.9, Date.today)).to be_tropical
      expect(season(52.5, Date.today)).not_to be_tropical
    end
  end

  it "treats a crop without a window as plantable any time" do
    expect(season(52.5, Date.new(2027, 12, 1)).plantable?(any_time)).to be(true)
  end

  it "assumes the northern hemisphere when the latitude is unknown" do
    expect(season(nil, Date.new(2027, 12, 1)).plantable?(tomato)).to be(false)
  end

  describe "#description" do
    it "describes the climate for the AI" do
      expect(season(-22.9, Date.new(2027, 12, 1)).description).to include("tropical", "no cold season")
      expect(season(-34.6, Date.new(2027, 12, 1)).description).to include("southern hemisphere", "summer")
      expect(season(52.5, Date.new(2027, 12, 1)).description).to include("northern hemisphere", "winter")
    end
  end

  # Nights are too cold outside for tender crops (used for the indoors hint)
  describe "#cold?" do
    it "is cold from November to March in the north, and six months later in the south" do
      expect(described_class.new(latitude: 52.5, date: Date.new(2026, 12, 3))).to be_cold
      expect(described_class.new(latitude: 52.5, date: Date.new(2027, 6, 3))).not_to be_cold
      expect(described_class.new(latitude: -34.6, date: Date.new(2027, 6, 3))).to be_cold
    end

    it "is never cold in the tropics" do
      expect(described_class.new(latitude: 10, date: Date.new(2026, 12, 3))).not_to be_cold
    end
  end

  # A crop with local data for the region (CropRegion) uses the LOCAL months as they are,
  # with no hemisphere shift and no tropical shortcut: the region knows best
  describe "with local months for the region" do
    let(:brazil) { create(:region, code: "BR") }
    let(:jambu) { create(:crop, sow_from_month: 4, sow_to_month: 6) }

    before { create(:crop_region, crop: jambu, region: brazil, sow_from_month: 9, sow_to_month: 11) } # Sep–Nov

    def local_season(date)
      described_class.new(latitude: -8.05, date: date, region: brazil) # Recife: tropical
    end

    it "is plantable only in the local months" do
      expect(local_season(Date.new(2027, 10, 1)).plantable?(jambu)).to be(true)
      expect(local_season(Date.new(2027, 5, 1)).plantable?(jambu)).to be(false)
    end

    it "shows the local months" do
      expect(local_season(Date.new(2027, 5, 1)).window_text(jambu)).to eq("Sep–Nov")
    end

    it "uses the catalog months in a region without local data" do
      germany = create(:region, code: "DE")
      season = described_class.new(latitude: 52.5, date: Date.new(2027, 5, 1), region: germany)

      expect(season.plantable?(jambu)).to be(true) # April–June, as stored
    end
  end
end
