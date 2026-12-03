require "rails_helper"

RSpec.describe CareTaskRules do
  let(:today) { Date.new(2027, 4, 10) }

  def first_task(crop, area_m2: 0.36)
    planting = create(:planting, crop: crop, area_m2: area_m2, planted_on: today)
    described_class.new(planting, today: today).call.first
  end

  # The sowing task says exactly how much to sow (PlantingQuantity), so beginners don't guess
  it "says how many seeds to sow and how far apart" do
    basil = create(:crop, name: "Basil", spacing_cm: 20, start_with: "seeds", seeds_per_packet: 300)

    task = first_task(basil)

    expect(task[:title]).to eq("Sow the basil")
    expect(task[:description]).to include("About 9 plants, 20 cm apart")
    expect(task[:steps].map { |step| step[:body] }.join).to include("20 cm apart")
  end

  it "plants young plants instead of sowing them" do
    tomato = create(:crop, name: "Cherry Tomato", spacing_cm: 50, start_with: "young_plants")

    task = first_task(tomato, area_m2: 0.5)

    expect(task[:title]).to eq("Plant the cherry tomato")
    expect(task[:description]).to include("Buy 2 young plants")
    expect(task[:steps].map { |step| step[:title] }).to include("Plant at the same depth")
  end
end
