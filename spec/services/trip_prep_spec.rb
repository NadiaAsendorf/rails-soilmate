require "rails_helper"

RSpec.describe TripPrep do
  let(:user) { create(:user) }
  let(:space) { create(:space, user: user, kind: "balcony", latitude: 52.52) }
  let(:plan) { create(:plan, space: space, status: "active") }
  let(:tomato) { create(:crop, name: "Cherry Tomato", category: "fruit", dry_days: 2) }
  let(:thyme) { create(:crop, name: "Thyme", category: "herb", dry_days: 10) }
  let(:july) { Date.new(2027, 7, 1) }

  def prep(from: july, days: 5)
    user.update!(away_from: from, away_until: from + days - 1)
    described_class.new(user).call
  end

  def verdict_for(result, name)
    result[:crops].find { |crop| crop[:name] == name }[:verdict]
  end

  it "is nil without a trip" do
    expect(described_class.new(user).call).to be_nil
  end

  it "says the plants will be fine on their own on a short trip" do
    create(:planting, plan: plan, crop: thyme, stage: "growing", stage_chosen: true)

    result = prep(days: 5)

    expect(result).to include(days: 5, verdict: :fine)
    expect(result[:headline]).to eq("Your plants should be fine on their own")
    expect(result[:tips].map { |tip| tip[:title] }).to include("Water deeply", "Pick what's ripe")
  end

  # A tomato in a pot lasts 2 days, with a bottle or a wick about twice as long
  it "suggests watering tricks when the plants can make it with a little help" do
    create(:planting, plan: plan, crop: tomato, stage: "growing", stage_chosen: true)

    result = prep(days: 4)

    expect(result[:verdict]).to eq(:with_tricks)
    expect(result[:headline]).to eq("Your plants can make it with a few tricks")
    expect(result[:tips].map { |tip| tip[:title] }).to include("Water bottle drip", "Wick watering", "Cover the soil")
    expect(result[:tips].map { |tip| tip[:title] }).not_to include("Ask someone to water")
  end

  it "asks for a plant sitter, and how often, when the trip is too long" do
    create(:planting, plan: plan, crop: tomato, stage: "growing", stage_chosen: true)
    create(:planting, plan: plan, crop: thyme, stage: "growing", stage_chosen: true)

    result = prep(days: 10)

    expect(result[:verdict]).to eq(:needs_help)
    expect(result[:headline]).to eq("Ask someone to water while you're away")
    expect(result[:text]).to include("Cherry Tomato", "every 2 days")
    expect(verdict_for(result, "Cherry Tomato")).to eq(:needs_help)
    expect(verdict_for(result, "Thyme")).to eq(:fine)
    expect(result[:tips].map { |tip| tip[:title] }).to include("Ask someone to water")
  end

  it "suggests a drip watering kit for a very long trip" do
    create(:planting, plan: plan, crop: tomato, stage: "growing", stage_chosen: true)

    expect(prep(days: 21)[:tips].map { |tip| tip[:title] }).to include("Drip watering kit")
  end

  # Tiny roots dry out fast; in the ground and in winter the soil stays moist much longer
  describe "what changes how long a plant lasts" do
    it "halves it for seedlings" do
      create(:planting, plan: plan, crop: thyme, stage: "seedling", stage_chosen: true)

      expect(prep(days: 8)[:verdict]).to eq(:with_tricks)
    end

    it "doubles it in the ground (a garden or an allotment)" do
      space.update!(kind: "garden")
      create(:planting, plan: plan, crop: tomato, stage: "growing", stage_chosen: true)

      expect(prep(days: 4)[:verdict]).to eq(:fine)
    end

    it "triples it in the cold months, but not indoors" do
      create(:planting, plan: plan, crop: tomato, stage: "growing", stage_chosen: true)
      expect(prep(from: Date.new(2027, 12, 1), days: 6)[:verdict]).to eq(:fine)

      space.update!(kind: "windowsill")
      expect(prep(from: Date.new(2027, 12, 1), days: 6)[:verdict]).to eq(:needs_help)
    end
  end

  it "suggests picking quick tray crops and sowing them again instead of watering them" do
    cress = create(:crop, name: "Garden Cress", category: "leafy", dry_days: 1, sow_from_month: nil, sow_to_month: nil)
    create(:planting, plan: plan, crop: cress, stage: "growing", stage_chosen: true)

    result = prep(days: 7)

    expect(result[:crops].first).to include(verdict: :pick)
    expect(result[:crops].first[:note]).to include("Pick it before you go", "sow it again")
    expect(result[:verdict]).to eq(:fine) # no plant sitter just for cress
  end

  it "leaves out crops that are done or died, and uses the category when a crop has no days" do
    create(:planting, plan: plan, crop: tomato, stage: "done")
    create(:planting, plan: plan, crop: tomato, stage: "growing", stage_chosen: true, health: "died")
    create(:planting, plan: plan, crop: create(:crop, name: "Mystery herb", category: "herb", dry_days: nil),
                      stage: "growing", stage_chosen: true)

    result = prep(days: 2)

    expect(result[:crops].map { |crop| crop[:name] }).to eq(["Mystery herb"])
    expect(result[:verdict]).to eq(:fine)
  end

  it "moves pots away from the radiator indoors instead of into the shade" do
    space.update!(kind: "windowsill")
    create(:planting, plan: plan, crop: thyme, stage: "growing", stage_chosen: true)

    titles = prep(days: 3)[:tips].map { |tip| tip[:title] }

    expect(titles).to include("Away from the heater")
    expect(titles).not_to include("Move pots into the shade")
  end
end
