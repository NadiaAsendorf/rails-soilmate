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
end
