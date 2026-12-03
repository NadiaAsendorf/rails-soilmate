require "rails_helper"

RSpec.describe IndoorAdvice do
  let(:december) { Date.new(2026, 12, 3) }
  let(:space) { create(:space, kind: "balcony", latitude: 52.5) }
  let(:cress) { create(:crop, name: "Garden Cress", sow_from_month: nil, sow_to_month: nil, min_temp_c: 5) }
  let(:garlic) { create(:crop, name: "Garlic", sow_from_month: 10, sow_to_month: 3, min_temp_c: -10) }

  def advice(crop, today: december, on: space)
    plan = create(:plan, space: on, status: "archived")
    described_class.new(create(:planting, plan: plan, crop: crop), today: today).call
  end

  it "tells a balcony gardener to grow tray crops indoors in winter" do
    expect(advice(cress)).to include(short: "Indoors for now")
    expect(advice(cress)[:text]).to include("bright windowsill", "at least 5 °C")
  end

  it "says nothing in summer, for hardy outdoor crops, or on a windowsill" do
    expect(advice(cress, today: Date.new(2027, 6, 3))).to be_nil
    expect(advice(garlic)).to be_nil
    expect(advice(cress, on: create(:space, kind: "windowsill"))).to be_nil
  end
end
