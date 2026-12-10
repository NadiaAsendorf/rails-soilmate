require "rails_helper"

# The lessons of a crop's growing guide (the learning path on the crop page)
RSpec.describe CropLessons do
  let(:crop) do
    build(:crop, how_to_sow: "Sow thinly.", watering: "Keep moist.", problems: nil, watch_out: "Slugs.",
                 ready_sign: "Big leaves.")
  end
  let(:quantity) { { plants: 15, packets: 1, text: "About 15 plants, 20 cm apart: 1 packet." } }

  it "starts with how much to plant, then each guide text that is filled in, in growing order" do
    lessons = described_class.new(crop, quantity).call

    expect(lessons.first)
      .to eq(key: "quantity", title: "How much to plant", text: "About 15 plants, 20 cm apart: 1 packet.")
    expect(lessons.map { |lesson| lesson[:key] }).to eq(%w[quantity sow watering problems ready])
    expect(lessons.find { |lesson| lesson[:key] == "problems" }).to include(title: "Watch out for", text: "Slugs.")
  end

  it "skips how much to plant when it isn't known" do
    expect(described_class.new(crop, nil).call.first[:key]).to eq("sow")
  end

  it "only uses lessons the planting can remember" do
    keys = described_class.new(build(:crop, companions: "Beans.", in_the_kitchen: "Soup.", preserving: "Freeze."),
                               quantity).call.map { |lesson| lesson[:key] }

    expect(keys - Planting::LESSONS).to be_empty
  end

  # The badge: every lesson of this crop ticked "Got it"
  it "knows when every lesson was learned" do
    lessons = described_class.new(crop, nil)

    expect(lessons.complete?(%w[sow watering])).to be(false)
    expect(lessons.complete?(%w[sow watering problems ready])).to be(true)
  end
end
