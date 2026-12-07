require "rails_helper"

RSpec.describe GardenLayout do
  let(:space) { create(:space, area_m2: 4) }
  let(:plan) { create(:plan, space: space) }

  def planting(name, area, category: "leafy")
    create(:planting, plan: plan, crop: create(:crop, name: name, category: category), area_m2: area)
  end

  def area_of(block)
    block[:w] * block[:h]
  end

  it "gives each crop a block sized by its share of the space, and the rest as free space" do
    basil = planting("Basil", 1)
    kale = planting("Kale", 2)

    layout = described_class.new(space, [basil, kale]).call
    blocks = layout[:blocks]

    expect(blocks.map { |block| block[:name] }).to contain_exactly("Kale", "Basil", "Free")
    total = layout[:width] * layout[:height]
    kale_block = blocks.find { |block| block[:name] == "Kale" }
    free_block = blocks.find { |block| block[:free] }
    expect(area_of(kale_block) / total).to be_within(0.01).of(0.5)
    expect(area_of(free_block) / total).to be_within(0.01).of(0.25)
  end

  # Together the blocks fill the drawing exactly, without overlapping
  it "fills the whole drawing" do
    crops = [planting("Basil", 0.5), planting("Kale", 1), planting("Chard", 1.5)]

    layout = described_class.new(space, crops).call

    expect(layout[:blocks].sum { |block| area_of(block) }).to be_within(0.01).of(layout[:width] * layout[:height])
    layout[:blocks].each do |block|
      expect(block[:x] + block[:w]).to be <= layout[:width] + 0.001
      expect(block[:y] + block[:h]).to be <= layout[:height] + 0.001
    end
  end

  it "keeps each block's crop details for the labels and colours" do
    basil = planting("Basil", 1, category: "herb")
    basil.update!(stage: "growing")

    layout = described_class.new(space, [basil]).call

    expect(layout[:blocks].first).to include(name: "Basil", area_m2: 1, category: "herb", free: false,
                                             planting_id: basil.id, stage: "growing")
  end

  # Plans can plant more than the space says (e.g. the space size is a rough guess): then no free block
  it "has no free block when the crops use the whole space or more" do
    layout = described_class.new(space, [planting("Kale", 3), planting("Chard", 2)]).call

    expect(layout[:blocks].none? { |block| block[:free] }).to be(true)
  end

  it "leaves out crops without an area" do
    layout = described_class.new(space, [planting("Basil", nil), planting("Kale", 1)]).call

    expect(layout[:blocks].map { |block| block[:name] }).to eq(%w[Kale Free])
  end

  it "has nothing to draw without crops" do
    expect(described_class.new(space, []).call).to be_nil
  end
end
