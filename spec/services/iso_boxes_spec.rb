require "rails_helper"

RSpec.describe IsoBoxes do
  let(:projection) { IsoProjection.new(length_m: 2.5, width_m: 1.6) }

  def boxes(areas)
    described_class.new(projection, length_m: 2.5, width_m: 1.6, areas: areas).call
  end

  it "makes one box per crop, each with its faces and where its plants stand" do
    result = boxes([0.5, 1.0, 0.3, 0.8, 0.4])

    expect(result.size).to eq(5)
    expect(result.first.keys).to include(:top, :soil, :left_side, :right_side, :x, :y, :w, :plants, :layer)
  end

  it "gives each box its own drawing layer, back to front" do
    expect(boxes([0.5, 0.5, 0.5, 0.5, 0.5]).map { |box| box[:layer] }.sort).to eq([0, 1, 2, 3, 4])
  end

  it "draws more plants on a bigger area, from 1 to 3" do
    expect(boxes([0.1, 0.5, 5.0]).map { |box| box[:plants] }).to eq([1, 2, 3])
  end

  # The crop's name sits on its own box (not under it, where it covered the box in front)
  it "says where the name goes: on the box's front, between its rim and the floor" do
    boxes([0.5, 1.0, 0.3]).each do |box|
      floor_y = box[:left_side].split.map { |point| point.split(",").last.to_f }.max
      expect(box[:label_y]).to be > box[:y]
      expect(box[:label_y]).to be < projection.percent(floor_y, projection.height)
    end
  end

  it "places the plants inside the drawing" do
    boxes([0.5, 1.0, 0.3, 0.8, 0.4]).each do |box|
      expect(box[:x]).to be_between(0, 100)
      expect(box[:y]).to be_between(0, 100)
    end
  end
end
