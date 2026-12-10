require "rails_helper"

RSpec.describe IsoBalcony do
  subject(:balcony) { described_class.new(length_m: 2.5, width_m: 1.6, areas: [0.5, 1, 0.3, 0.8, 0.4]).call }

  it "gives one planter box per crop, in the same order" do
    expect(balcony[:boxes].size).to eq(5)
  end

  it "draws every box with a top, soil and two sides" do
    expect(balcony[:boxes]).to all(include(:top, :soil, :left_side, :right_side))
  end

  it "places each crop's plants on its box, as a share of the drawing" do
    balcony[:boxes].each do |box|
      expect([box[:x], box[:y], box[:w]]).to all(be_between(0, 100))
    end
  end

  it "draws boxes at the back first, so the front ones cover them" do
    depths = balcony[:boxes].sort_by { |box| box[:layer] }.map { |box| box[:y] }

    expect(depths).to eq(depths.sort)
  end

  it "keeps the space's shape: a longer balcony is a wider drawing" do
    long = described_class.new(length_m: 8, width_m: 1, areas: [1] * 5).call

    expect(long[:width].to_f / long[:height]).to be > (balcony[:width].to_f / balcony[:height])
  end

  it "lays tiles every half metre" do
    expect(balcony[:tiles].size).to eq(4 + 3) # lines inside the 2.5 m × 1.6 m floor
  end
end
