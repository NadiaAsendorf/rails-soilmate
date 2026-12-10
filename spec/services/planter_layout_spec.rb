require "rails_helper"

RSpec.describe PlanterLayout do
  it "gives each crop a part of the planter as long as its area needs" do
    # 1.6 m wide: 2.4 m² takes 1.5 m of the 2.5 m planter (60 %), 0.8 m² takes 0.5 m (20 %, raised to the 25 % minimum)
    layout = described_class.new(length_m: 2.5, width_m: 1.6, areas: [2.4, 0.8]).call

    expect(layout[:slots]).to eq([{ left: 0.0, width: 60.0 }, { left: 60.0, width: 25.0 }])
    expect(layout[:free]).to eq(left: 85.0, width: 15.0)
  end

  # A few small crops on a big balcony were thin slivers on phones ("G…", "Mi") next to a huge "Room to grow"
  it "lets the crops fill most of the planter, so their names fit on a phone" do
    layout = described_class.new(length_m: 2.25, width_m: 1.5, areas: [0.1, 0.1, 0.1]).call

    expect(layout[:slots].map { |slot| slot[:width] }).to all(eq(PlanterLayout::MIN_SLOT_PERCENT))
    expect(layout[:free]).to eq(left: 75.0, width: 25.0)
  end

  it "keeps a tiny crop wide enough to draw" do
    layout = described_class.new(length_m: 4, width_m: 1, areas: [0.05, 2]).call

    expect(layout[:slots].first[:width]).to be >= PlanterLayout::MIN_SLOT_PERCENT
  end

  it "shares the planter out when the crops need more than it has" do
    layout = described_class.new(length_m: 1, width_m: 1, areas: [1, 3]).call

    expect(layout[:slots].sum { |slot| slot[:width] }).to be_within(0.01).of(100)
    expect(layout[:free]).to be_nil
  end

  it "draws the planter to scale: #{PlanterLayout::FULL_WIDTH_M} m or more fills the scene" do
    width = ->(length) { described_class.new(length_m: length, width_m: 1, areas: [0.5]).call[:width] }

    expect(width.call(PlanterLayout::FULL_WIDTH_M)).to eq(100.0)
    expect(width.call(8)).to eq(100.0)
    expect(width.call(PlanterLayout::FULL_WIDTH_M / 2)).to eq(50.0)
  end

  it "keeps a tiny planter wide enough to draw" do
    expect(described_class.new(length_m: 0.2, width_m: 0.2, areas: []).call[:width])
      .to eq(PlanterLayout::MIN_WIDTH_PERCENT)
  end

  it "shows no measurements (no ruler)" do
    expect(described_class.new(length_m: 2.5, width_m: 1.6, areas: [1]).call).not_to have_key(:ticks)
  end
end
