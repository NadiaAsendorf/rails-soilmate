require "rails_helper"
require Rails.root.join("db/seeds/crops")

# The crop picker shows the catalog by group, so every seeded crop needs one (Crop::GROUPS),
# and the onboarding food tags must point at real crops (Crop::FOOD_TAG_CROPS)
RSpec.describe "Crop groups and food tags" do
  let(:names) { CROP_CATALOG.map { |crop| crop[:name] } }

  it "puts every catalog crop in exactly one group" do
    expect(Crop::GROUPS.values.flatten).to match_array(names)
  end

  it "only names catalog crops in the food tags, and covers every onboarding tag but herbs" do
    expect(names).to include(*Crop::FOOD_TAG_CROPS.values.flatten)
    expect(Crop::FOOD_TAG_CROPS.keys + ["herbs"]).to match_array(User::FOOD_OPTIONS)
  end
end
