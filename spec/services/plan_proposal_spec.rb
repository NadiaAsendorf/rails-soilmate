require "rails_helper"

RSpec.describe PlanProposal do
  let(:april) { Date.new(2027, 4, 10) }
  let(:space) { create(:space, area_m2: 6, sun_hours_per_day: 6.5) }
  let(:tomato) { create(:crop, name: "Tomato", sun_hours_min: 6, sow_from_month: 3, sow_to_month: 5) }
  let(:lettuce) { create(:crop, name: "Lettuce", sun_hours_min: 4, sow_from_month: 3, sow_to_month: 9) }
  let(:proposal_maker) { described_class.new(space, [tomato, lettuce], max_crops: 5, today: april) }

  def from_ai(crops, title: "Salads")
    proposal_maker.from_ai({ "title" => title, "summary" => "Fresh.", "crops" => crops }, default_title: "My plan")
  end

  it "builds the proposal JSON from crops and areas" do
    expect(described_class.build("Salads", "Fresh.", [{ crop: tomato, area_m2: 2 }])).to eq(
      "title" => "Salads", "summary" => "Fresh.",
      "crops" => [{ "crop_id" => tomato.id, "name" => "Tomato", "area_m2" => 2.0 }]
    )
  end

  it "keeps the AI's crops and areas when they fit" do
    proposal, left_out = from_ai([{ "name" => "tomato", "area_m2" => 4 }, { "name" => "Lettuce", "area_m2" => 2 }])

    expect(proposal["crops"].map { |crop| [crop["name"], crop["area_m2"]] }).to eq([["Tomato", 4.0], ["Lettuce", 2.0]])
    expect(left_out).to be_nil
  end

  it "uses the default title when the AI gives none" do
    proposal, = from_ai([{ "name" => "Tomato", "area_m2" => 2 }], title: "")

    expect(proposal["title"]).to eq("My plan")
  end

  it "says why a crop the AI named can't go in, and skips made-up ones" do
    create(:crop, name: "Strawberries", sun_hours_min: 4, sow_from_month: 6, sow_to_month: 8)

    proposal, left_out = from_ai([{ "name" => "Lettuce", "area_m2" => 2 }, { "name" => "Strawberries", "area_m2" => 1 },
                                  { "name" => "Moon Melon", "area_m2" => 1 }])

    expect(proposal["crops"].map { |crop| crop["name"] }).to eq(["Lettuce"])
    expect(left_out).to eq("Strawberries (plant Jun–Aug) can't go in the plan right now.")
  end

  it "has no proposal when none of the crops can go in" do
    proposal, = from_ai([{ "name" => "Moon Melon", "area_m2" => 1 }])

    expect(proposal).to be_nil
  end

  it "keeps at most max_crops" do
    small = described_class.new(space, [tomato, lettuce], max_crops: 1, today: april)

    proposal, = small.from_ai({ "crops" => [{ "name" => "Tomato" }, { "name" => "Lettuce" }] }, default_title: "x")

    expect(proposal["crops"].size).to eq(1)
  end

  # Crops the AI adds that aren't in our catalog yet stay apart, with all their values, until approval
  it "keeps new crops from the AI apart in new_crops" do
    suggestion = CropSuggestion.new("name" => "Jambu", "days_to_harvest" => 50)

    proposal = described_class.build("T", "S", [{ crop: tomato, area_m2: 2 }, { crop: suggestion, area_m2: 1 }])

    expect(proposal["crops"].map { |crop| crop["name"] }).to eq(["Tomato"])
    expect(proposal["new_crops"]).to eq([{ "name" => "Jambu", "days_to_harvest" => 50, "area_m2" => 1.0 }])
  end

  it "has no new_crops key when the AI added none" do
    expect(described_class.build("T", "S", [{ crop: tomato, area_m2: 2 }])).not_to have_key("new_crops")
  end
end
