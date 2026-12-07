require "rails_helper"

RSpec.describe ShoppingList do
  let(:space) { create(:space, growing_methods: %w[pots], soil_depth: "medium") } # 40 cm deep
  let(:tomato) { create(:crop, name: "Cherry Tomato", start_with: "young_plants", spacing_cm: 50) }
  let(:basil) do
    create(:crop, name: "Basil", category: "herb", start_with: "seeds", spacing_cm: 20, seeds_per_packet: 300)
  end
  let(:cress) { create(:crop, name: "Garden Cress", start_with: "seeds", spacing_cm: 1, seeds_per_packet: 5000) }

  def list(*items)
    described_class.new(space, items.map { |crop, area| { crop: crop, area_m2: area } }).call
  end

  it "says what to buy for each crop: packets of seeds or young plants" do
    plants = list([tomato, 0.5], [basil, 0.2])[:plants]

    expect(plants).to include({ name: "Cherry Tomato", amount: "2 young plants", note: "from a garden centre" },
                              { name: "Basil", amount: "1 packet of seeds", note: "you'll sow about 10 seeds" })
  end

  it "adds pots and compost for container growing" do
    supplies = list([tomato, 0.5], [basil, 0.2])[:supplies].index_by { |item| item[:name] }

    expect(supplies["Big pots (about 20 L)"][:amount]).to eq("2")
    expect(supplies["Boxes or pots for the rest"][:amount]).to eq("2 boxes (80 × 20 cm)")
    expect(supplies["Potting compost"][:amount]).to eq("3 bags of 40 L") # 0.2 m² × 40 cm × 10 = 80 L, + 2 × 20 L
    expect(supplies["Canes or netting"][:note]).to include("Cherry Tomato")
    expect(supplies).to include("Watering can")
  end

  it "uses seed trays and seed compost for tray crops" do
    supplies = list([cress, 0.25])[:supplies].index_by { |item| item[:name] }

    expect(supplies["Seed trays"][:amount]).to eq("2")
    expect(supplies["Seed compost"][:amount]).to eq("8 L")
    expect(supplies).not_to include("Potting compost")
  end

  it "tops up a raised bed instead of filling pots" do
    space.update!(growing_methods: %w[raised_bed])

    supplies = list([basil, 1.5])[:supplies].index_by { |item| item[:name] }

    expect(supplies["Compost to top up the bed"][:amount]).to eq("2 bags of 40 L")
    expect(supplies).not_to include("Big pots (about 20 L)")
  end

  # Pots and a raised bed: we can't tell which crop goes where, so the containers are listed
  it "lists pots when the space has pots as well as a bed" do
    space.update!(growing_methods: %w[pots raised_bed])

    supplies = list([basil, 1.5])[:supplies].map { |item| item[:name] }

    expect(supplies).not_to include("Compost to top up the bed")
  end

  it "can be made from a plan" do
    plan = create(:plan, space: space)
    create(:planting, plan: plan, crop: basil, area_m2: 0.2)

    expect(described_class.for_plan(plan).call[:plants].map { |item| item[:name] }).to eq(["Basil"])
  end

  it "caps a proposal's tray crops like the approval does" do
    cress.update!(max_area_m2: 0.25)
    proposal = { "crops" => [{ "crop_id" => cress.id, "area_m2" => 1.0 }] }

    supplies = described_class.for_proposal(space, proposal).call[:supplies].index_by { |item| item[:name] }

    expect(supplies["Seed trays"][:amount]).to eq("2")
  end
end
