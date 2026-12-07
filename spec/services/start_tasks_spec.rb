require "rails_helper"

# Day 1 of a new plan: buy what you need, then sow or plant every crop
RSpec.describe StartTasks do
  let(:today) { Date.new(2027, 4, 10) }
  let(:plan) { create(:plan, space: create(:space, growing_methods: %w[pots], soil_depth: "medium")) }
  let(:basil) { create(:crop, name: "Basil", spacing_cm: 20, start_with: "seeds", seeds_per_packet: 300) }
  let(:tomato) { create(:crop, name: "Cherry Tomato", spacing_cm: 50, start_with: "young_plants") }

  def tasks(*plantings)
    described_class.new(plan, plantings, today: today).call
  end

  def planting(crop, area_m2:, planted_on: today)
    create(:planting, plan: plan, crop: crop, area_m2: area_m2, planted_on: planted_on)
  end

  it "starts with buying the seeds and supplies, from the shopping list" do
    supplies = tasks(planting(basil, area_m2: 0.36)).first

    expect(supplies).to include(title: "Get your seeds and supplies", due_on: today, priority: "important")
    expect(supplies[:steps].map { |step| step[:body] }.join).to include("Basil: 1 packet of seeds", "Watering can")
  end

  # The sowing task says exactly how much to sow (PlantingQuantity), so beginners don't guess
  it "says how many seeds to sow and how far apart" do
    task = tasks(planting(basil, area_m2: 0.36)).last

    expect(task[:title]).to eq("Sow the basil")
    expect(task[:description]).to include("About 9 plants, 20 cm apart")
    expect(task[:steps].map { |step| step[:body] }.join).to include("20 cm apart")
  end

  it "plants young plants instead of sowing them" do
    task = tasks(planting(tomato, area_m2: 0.5)).last

    expect(task[:title]).to eq("Plant the cherry tomato")
    expect(task[:description]).to include("Buy 2 young plants")
    expect(task[:steps].map { |step| step[:title] }).to include("Plant at the same depth")
  end

  it "starts with finding a windowsill when it's too cold outside" do
    plan.space.update!(latitude: 52.5)
    cress = create(:crop, name: "Garden Cress", sow_from_month: nil, sow_to_month: nil, spacing_cm: 1)

    task = described_class.new(plan, [planting(cress, area_m2: 0.25, planted_on: Date.new(2026, 12, 3))],
                               today: Date.new(2026, 12, 3)).call.last

    expect(task[:steps].first[:title]).to eq("Bring it indoors")
  end

  it "has nothing to do for crops that are already growing" do
    expect(tasks(planting(basil, area_m2: 0.36, planted_on: today - 20))).to eq([])
  end
end
