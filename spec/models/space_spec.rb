require "rails_helper"

RSpec.describe Space, type: :model do
  it "has a valid factory" do
    expect(build(:space)).to be_valid
  end

  describe "associations" do
    it { should belong_to(:user) }
    it { should have_many(:plans).dependent(:destroy) }
    it { should have_many(:chats).dependent(:destroy) }
  end

  describe "enums" do
    it do
      should define_enum_for(:kind)
        .with_values(balcony: "balcony", terrace: "terrace", garden: "garden")
        .backed_by_column_of_type(:string)
        .validating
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
end
