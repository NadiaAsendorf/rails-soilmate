require "rails_helper"
require Rails.root.join("db/seeds/crops")
require Rails.root.join("db/seeds/crop_lessons")

# Every crop page has a full growing guide, so every seeded crop needs its learning texts
RSpec.describe "CROP_LESSONS" do
  let(:names) { CROP_CATALOG.map { |crop| crop[:name] } }

  it "has lessons for every crop in the catalog, and none for unknown crops" do
    expect(CROP_LESSONS.keys).to match_array(names)
  end

  it "fills in every lesson" do
    CROP_LESSONS.each do |name, lesson|
      expect(lesson.keys).to match_array(%i[origin how_to_sow watering companions in_the_kitchen]), name
      expect(lesson.values).to all(be_present), name
    end
  end
end
