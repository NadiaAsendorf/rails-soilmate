require "rails_helper"

RSpec.describe Space, type: :model do
  it "has a valid factory" do
    expect(build(:space)).to be_valid
  end

  describe "associations" do
    it { should belong_to(:user) }
    it { should have_many(:plans).dependent(:destroy) }
    it { should have_many(:chats).dependent(:destroy) }
    it { should belong_to(:region).optional }
  end

  describe "enums" do
    it do
      should define_enum_for(:kind)
        .with_values(windowsill: "windowsill", balcony: "balcony", terrace: "terrace",
                     garden: "garden", allotment: "allotment")
        .backed_by_column_of_type(:string)
        .validating
    end

    # How the user grows (several at once, e.g. pots and a raised bed): decides depth, supplies
    # and what the AI suggests
    it "accepts several growing methods from the list, and none (not sure)" do
      expect(build(:space, growing_methods: %w[pots raised_bed])).to be_valid
      expect(build(:space, growing_methods: [])).to be_valid
      expect(build(:space, growing_methods: %w[pots hydroponics])).not_to be_valid
    end

    it "drops blanks and repeats from the form's checkboxes" do
      expect(build(:space, growing_methods: ["", "pots", "pots", "vertical"]).growing_methods)
        .to eq(%w[pots vertical])
    end

    it "says whether it grows in any of some methods" do
      space = build(:space, growing_methods: %w[pots raised_bed])

      expect(space.grows_in?("raised_bed", "in_ground")).to be(true)
      expect(space.grows_in?("vertical")).to be(false)
    end

    it do
      should define_enum_for(:soil_depth)
        .with_values(shallow: "shallow", medium: "medium", deep: "deep")
        .backed_by_column_of_type(:string)
        .validating(allowing_nil: true)
    end

    it do
      should define_enum_for(:wind)
        .with_values(sheltered: "sheltered", some_wind: "some_wind", windy: "windy")
        .backed_by_column_of_type(:string)
        .validating(allowing_nil: true)
    end

    it do
      should define_enum_for(:water_access)
        .with_values(tap_nearby: "tap_nearby", carry_water: "carry_water")
        .backed_by_column_of_type(:string)
        .validating(allowing_nil: true)
    end

    it do
      should define_enum_for(:orientation)
        .with_values(north: "north", east: "east", south: "south", west: "west")
        .backed_by_column_of_type(:string)
        .validating(allowing_nil: true)
    end
  end

  # A photo of the space, uploaded in the onboarding (Active Storage)
  describe "photo" do
    it "accepts an image" do
      space = build(:space)
      space.photo.attach(fixture_file_upload("space.jpg", "image/jpeg"))

      expect(space).to be_valid
    end

    it "rejects a file that is not an image" do
      space = build(:space)
      space.photo.attach(fixture_file_upload("notes.txt", "text/plain"))

      expect(space).not_to be_valid
      expect(space.errors[:photo]).to include("must be a JPG, PNG, WEBP or HEIC image")
    end
  end

  describe "validations" do
    it { should validate_presence_of(:name) }
    it { should validate_presence_of(:city) }
    it { should validate_numericality_of(:area_m2).is_greater_than(0).allow_nil }
    it { should validate_numericality_of(:sun_hours_per_day).is_in(0..24).allow_nil }
  end

  describe "#indoors?" do
    it "is true for a windowsill only" do
      expect(build(:space, kind: "windowsill")).to be_indoors
      expect(build(:space, kind: "balcony")).not_to be_indoors
    end
  end

  # The soil depth choices as centimetres, to compare with each crop's min_depth_cm
  describe "#soil_depth_cm" do
    it "gives the deepest crop roots each choice has room for" do
      expect(build(:space, soil_depth: "shallow").soil_depth_cm).to eq(20)
      expect(build(:space, soil_depth: "medium").soil_depth_cm).to eq(40)
      expect(build(:space, soil_depth: "deep").soil_depth_cm).to eq(60)
    end

    it "is nil when the depth is unknown" do
      expect(build(:space, soil_depth: nil).soil_depth_cm).to be_nil
    end
  end

  describe "#planning_area_m2" do
    it "is the space's own size when the gardener gave one" do
      expect(build(:space, kind: "balcony", area_m2: 6).planning_area_m2).to eq(6)
    end

    # The size is optional: plans still need room to split between the crops
    it "is a typical size for the kind of space when the size is missing" do
      expect(build(:space, kind: "windowsill", area_m2: nil).planning_area_m2).to eq(0.5)
      expect(build(:space, kind: "terrace", area_m2: nil).planning_area_m2).to eq(8)
    end
  end

  it "keeps decimals for area and sun hours" do
    space = create(:space, area_m2: 4.5, sun_hours_per_day: 6.5)

    expect(space.reload.area_m2).to eq(4.5)
    expect(space.sun_hours_per_day).to eq(6.5)
  end

  describe "finding the location from the city" do
    let(:locator) { instance_double(CityLocator, call: { latitude: 41.39, longitude: 2.17 }) }

    before { allow(CityLocator).to receive(:new).and_return(locator) }

    it "fills in the coordinates when the city is set" do
      space = create(:space, city: "Barcelona", latitude: nil, longitude: nil)

      expect(space).to have_attributes(latitude: 41.39, longitude: 2.17)
      expect(CityLocator).to have_received(:new).with("Barcelona")
    end

    it "looks the city up again when it changes" do
      space = create(:space, city: "Berlin")

      space.update!(city: "Barcelona")

      expect(space.reload).to have_attributes(latitude: 41.39, longitude: 2.17)
    end

    it "keeps coordinates that were given on purpose (e.g. the seeds)" do
      space = create(:space, city: "Berlin", latitude: 52.52, longitude: 13.4)

      expect(space.latitude).to eq(52.52)
      expect(CityLocator).not_to have_received(:new)
    end

    # The city drop list clears the coordinates when a city is typed by hand (edit page),
    # so the old coordinates must be replaced by the new city's ones
    it "looks the city up when it changes and the coordinates were cleared" do
      space = create(:space, city: "Berlin", latitude: 52.52, longitude: 13.4)

      space.update!(city: "Barcelona", latitude: "", longitude: "")

      expect(space.reload).to have_attributes(latitude: 41.39, longitude: 2.17)
    end

    it "still saves the space when the city can't be found" do
      allow(locator).to receive(:call).and_return(nil)

      expect(create(:space, city: "Atlantis", latitude: nil, longitude: nil)).to be_persisted
    end
  end

  # The two sides (metres) let My Space draw the space to scale (the live garden card)
  describe "length and width" do
    it "accepts positive sides, or none" do
      expect(build(:space, length_m: 2.5, width_m: 1.6)).to be_valid
      expect(build(:space, length_m: nil, width_m: nil)).to be_valid
      expect(build(:space, length_m: 0, width_m: 1)).not_to be_valid
      expect(build(:space, length_m: 2, width_m: -1)).not_to be_valid
    end

    it "sets the size from the two sides" do
      space = create(:space, area_m2: 6, length_m: 2.5, width_m: 1.6)

      expect(space.area_m2).to eq(4)
    end

    it "forgets the sides when only the size changes, so the drawing follows the new size" do
      space = create(:space, length_m: 2.5, width_m: 1.6)

      space.update!(area_m2: 10)

      expect([space.length_m, space.width_m]).to eq([nil, nil])
      expect(space.area_m2).to eq(10)
    end

    it "uses the saved sides for the drawing" do
      expect(build(:space, length_m: 2.5, width_m: 1.6).length_and_width).to eq([2.5, 1.6])
    end

    it "works the sides out from the size with a typical shape when they're not set" do
      length, width = build(:space, kind: "balcony", area_m2: 4).length_and_width

      expect(length).to be > width
      expect(length * width).to be_within(0.15).of(4)
    end

    it "works them out from the typical size when the size is not set either" do
      length, width = build(:space, kind: "windowsill", area_m2: nil).length_and_width

      expect(length * width).to be_within(0.1).of(Space::TYPICAL_AREA_M2["windowsill"])
    end
  end

  # The region (country) decides which AI crops are offered and their local planting months
  describe "region" do
    it "goes in the region of the country picked from the city drop list" do
      space = create(:space, city: "Recife, Brazil", country_code: "BR", country_name: "Brazil")

      expect(space.region).to have_attributes(code: "BR", name: "Brazil")
    end

    it "finds the country with the city lookup when the city is typed by hand" do
      locator = instance_double(CityLocator, call: { latitude: 35.68, longitude: 139.69,
                                                     country_code: "JP", country_name: "Japan" })
      allow(CityLocator).to receive(:new).and_return(locator)

      space = create(:space, city: "Tokyo", latitude: nil, longitude: nil)

      expect(space.region).to have_attributes(code: "JP", name: "Japan")
    end

    it "shares one region between all the spaces of a country" do
      first = create(:space, country_code: "BR", country_name: "Brazil")
      second = create(:space, country_code: "BR", country_name: "Brazil")

      expect(second.region).to eq(first.region)
    end
  end
end
