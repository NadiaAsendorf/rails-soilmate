require "rails_helper"

RSpec.describe IsoProjection do
  subject(:projection) { described_class.new(length_m: 2.0, width_m: 1.0) }

  it "puts the back corner at the top and the front corner at the bottom" do
    back = projection.point(0, 0)
    front = projection.point(2.0, 1.0)

    expect(back.last).to be < front.last
  end

  it "draws a point higher up when it's raised" do
    expect(projection.point(1, 0, 1).last).to be < projection.point(1, 0, 0).last
  end

  it "keeps every floor corner inside the drawing" do
    [[0, 0], [2.0, 0], [2.0, 1.0], [0, 1.0]].each do |corner|
      x, y = projection.point(*corner)
      expect(x).to be_between(0, projection.width)
      expect(y).to be_between(0, projection.height)
    end
  end

  it "writes SVG points and lines" do
    expect(projection.points([0, 0], [2.0, 0])).to match(/\A[\d.]+,[\d.]+ [\d.]+,[\d.]+\z/)
    expect(projection.line([0, 0], [2.0, 0]).size).to eq(4)
  end
end
