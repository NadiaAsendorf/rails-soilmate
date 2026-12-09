require "rails_helper"

# A crop the AI proposes that isn't in our catalog yet. Every value is checked against sensible
# ranges before it can go in a proposal (and later in the database).
RSpec.describe CropSuggestion, type: :model do
  # What the AI sends back for one new crop (see PlanningInstructions::ANSWER_SCHEMA)
  def ai_values(overrides = {})
    {
      "name" => "Malabar Spinach", "local_name" => "Bertalha", "category" => "leafy", "area_m2" => 1.5,
      "sun_hours_min" => 4, "sow_from_month" => 9, "sow_to_month" => 3, "days_to_harvest" => 60,
      "min_temp_c" => 12, "max_temp_c" => 38, "min_depth_cm" => 25, "spacing_cm" => 30,
      "yield_g_per_m2" => 3000, "price_cents_per_kg" => 800, "start_with" => "seeds",
      "care_tip" => "Give it a trellis.", "watch_out" => "Snails love it.",
      "ready_sign" => "Leaves are big and glossy.", "local_tip" => "Sow when the rains start."
    }.merge(overrides)
  end

  it "accepts sensible values from the AI" do
    expect(described_class.new(ai_values)).to be_valid
  end

  it "refuses values outside sensible ranges" do
    expect(described_class.new(ai_values("days_to_harvest" => 2000))).not_to be_valid
    expect(described_class.new(ai_values("sow_from_month" => 13))).not_to be_valid
    expect(described_class.new(ai_values("category" => "tree"))).not_to be_valid
    expect(described_class.new(ai_values("start_with" => "magic beans"))).not_to be_valid
    expect(described_class.new(ai_values("name" => ""))).not_to be_valid
  end

  it "accepts a crop that can be planted any time (no months)" do
    expect(described_class.new(ai_values("sow_from_month" => nil, "sow_to_month" => nil))).to be_valid
  end

  it "ignores fields it doesn't know" do
    expect(described_class.new(ai_values("colour" => "green"))).to be_valid
  end

  it "tidies the name: 'malabar  spinach' -> 'Malabar Spinach'" do
    expect(described_class.new(ai_values("name" => " malabar  spinach ")).name).to eq("Malabar Spinach")
  end

  it "keeps the area within the plan, like a catalog crop" do
    expect(described_class.new(ai_values).fit_area(2)).to eq(2)
  end

  # Goes back and forth through the proposal JSON (messages.proposal["new_crops"])
  it "turns into a hash for the proposal and back" do
    suggestion = described_class.new(ai_values)

    expect(described_class.new(suggestion.to_h)).to have_attributes(name: "Malabar Spinach", days_to_harvest: 60)
    expect(suggestion.to_h).to include("name" => "Malabar Spinach", "local_tip" => "Sow when the rains start.")
  end

  it "splits the values into the crop's columns and the region's growing data" do
    suggestion = described_class.new(ai_values)

    expect(suggestion.crop_attributes).to include(name: "Malabar Spinach", category: "leafy", sun_hours_min: 4,
                                                  sow_from_month: 9, care_tip: "Give it a trellis.")
    expect(suggestion.region_attributes).to eq(sow_from_month: 9, sow_to_month: 3, days_to_harvest: 60,
                                               local_tip: "Sow when the rains start.")
  end
end
