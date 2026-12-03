require "rails_helper"

RSpec.describe CropChoices do
  let(:user) { create(:user, food_preferences: "tomatoes") }
  let(:space) { create(:space, user: user, sun_hours_per_day: 6, latitude: 52.5) }
  let(:december) { Date.new(2026, 12, 3) }

  it "shows the whole catalog by group, what fits first, with the reason for the rest" do
    tomato = create(:crop, name: "Cherry Tomato", sow_from_month: 3, sow_to_month: 6, min_depth_cm: 10)
    cress = create(:crop, name: "Garden Cress", category: "leafy", sow_from_month: nil, sow_to_month: nil,
                          sun_hours_min: 2, min_depth_cm: 5)

    groups = described_class.new(space, today: december).call

    expect(groups.map { |group| group[:label] }).to eq(["Tomatoes, peppers & co", "Quick trays & kits"])
    expect(groups.first[:crops]).to eq([{ crop: tomato, reason: "plant Mar–Jun", liked: true }])
    expect(groups.last[:crops]).to eq([{ crop: cress, reason: nil, liked: false }])
  end

  it "lists the crops that fit before the ones that don't" do
    late = create(:crop, name: "Bush Beans", sow_from_month: 5, sow_to_month: 7, min_depth_cm: 10)
    now = create(:crop, name: "Broad Beans", sow_from_month: 11, sow_to_month: 12, min_depth_cm: 10)

    crops = described_class.new(space, today: december).call.first[:crops].map { |choice| choice[:crop] }

    expect(crops).to eq([now, late])
  end
end
