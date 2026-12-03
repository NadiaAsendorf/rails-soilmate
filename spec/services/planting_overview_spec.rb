require "rails_helper"

RSpec.describe PlantingOverview do
  let(:today) { Date.new(2027, 5, 31) }
  let(:space) { create(:space, area_m2: 6, sun_hours_per_day: 6.5) }
  let(:plan) { create(:plan, space: space) }
  let(:tomato) do
    create(:crop, name: "Cherry Tomato", category: "fruit", days_to_harvest: 80, sun_hours_min: 6,
                  min_temp_c: 10, max_temp_c: 35, yield_g_per_m2: 4000, price_cents_per_kg: 700)
  end
  # Planted 40 days ago, first harvest expected in 40 days: halfway
  let(:planting) do
    create(:planting, plan: plan, crop: tomato, area_m2: 1, stage: "growing",
                      planted_on: today - 40, expected_harvest_on: today + 40)
  end

  subject(:overview) { described_class.new(planting, today: today).call }

  it "shows how far it is from planting to the first harvest" do
    expect(overview[:percent]).to eq(50)
    expect(overview[:days_left]).to eq(40)
    expect(overview[:total_days]).to eq(80)
  end

  describe "timeline" do
    it "lists the stages with estimated dates, marking where the plant is now" do
      expected = [
        { stage: "seedling", date: today - 40, state: :done },
        { stage: "growing", date: today - 20, state: :current },
        { stage: "fruiting", date: today + 8, state: :upcoming },
        { stage: "harvesting", date: today + 40, state: :upcoming }
      ]

      expect(overview[:timeline]).to eq(expected)
    end

    it "skips fruiting for leafy crops and herbs" do
      tomato.update!(category: "herb")

      expect(overview[:timeline].map { |step| step[:stage] }).to eq(%w[seedling growing harvesting])
    end
  end

  it "lists the next tasks for this crop only, soonest first" do
    later = create(:task, plan: plan, planting: planting, title: "Feed", due_on: today + 5)
    sooner = create(:task, plan: plan, planting: planting, title: "Water", due_on: today)
    create(:task, plan: plan, planting: planting, title: "Done already", due_on: today, status: "done")
    create(:task, plan: plan, title: "Another crop's task", due_on: today)

    expect(overview[:next_tasks]).to eq([sooner, later])
  end

  it "groups the next tasks by day, for a 'today, tomorrow, later' list" do
    water = create(:task, plan: plan, planting: planting, title: "Water", due_on: today)
    check = create(:task, plan: plan, planting: planting, title: "Check leaves", due_on: today)
    feed = create(:task, plan: plan, planting: planting, title: "Feed", due_on: today + 2)

    expect(overview[:next_tasks_by_day]).to eq([[today, [water, check]], [today + 2, [feed]]])
  end

  it "compares what was harvested with what this crop should give" do
    create(:harvest, planting: planting, weight_g: 300)
    create(:harvest, planting: planting, weight_g: 200)

    expect(overview[:harvested_g]).to eq(500)
    expect(overview[:expected_g]).to eq(4000) # 1 m² × 4000 g
    expect(overview[:money_saved_cents]).to eq(350) # 0.5 kg × €7
  end

  # Like Impact's "This season", for this one crop: picked, money, CO₂ and plastic vs expected
  it "sums up this crop's impact against what it should give" do
    create(:harvest, planting: planting, weight_g: 500)

    impact = overview[:impact]

    expect(impact[:actual]).to eq(harvest_g: 500, money_saved_cents: 350, co2_saved_g: 700, plastic_saved_g: 15)
    expect(impact[:expected]).to eq(harvest_g: 4000, money_saved_cents: 2800, co2_saved_g: 5600,
                                    plastic_saved_g: 120)
  end

  it "checks the crop gets enough sun in this space" do
    expect(overview[:sun]).to eq(needed: 6, available: 6.5, ok: true)

    space.update!(sun_hours_per_day: 4)
    expect(described_class.new(planting.reload, today: today).call[:sun][:ok]).to be(false)
  end

  # Tray crops on a balcony in winter belong on a windowsill (IndoorAdvice)
  it "says when the crop should grow indoors for now" do
    cress = create(:crop, name: "Garden Cress", sow_from_month: nil, sow_to_month: nil)
    december = create(:planting, plan: plan, crop: cress, planted_on: Date.new(2026, 12, 3))

    overview = described_class.new(december, today: Date.new(2026, 12, 3)).call

    expect(overview[:indoors]).to include(short: "Indoors for now")
    expect(described_class.new(planting, today: today).call[:indoors]).to be_nil
  end
end
