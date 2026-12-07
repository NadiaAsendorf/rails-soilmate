require "rails_helper"
require Rails.root.join("db/seeds/crops")
require Rails.root.join("db/seeds/crop_dry_days")

# Away mode (TripPrep) needs to know how long every crop lasts without water
RSpec.describe "CROP_DRY_DAYS" do
  let(:names) { CROP_CATALOG.map { |crop| crop[:name] } }

  it "has a number of days for every crop in the catalog, and none for unknown crops" do
    expect(CROP_DRY_DAYS.keys).to match_array(names)
    expect(CROP_DRY_DAYS.values).to all(be_an(Integer).and(be_between(1, 21)))
  end
end
