require "rails_helper"

RSpec.describe CropFinder do
  let(:april) { Date.new(2027, 4, 10) }
  let(:user) { create(:user, food_preferences: "tomatoes") }
  let(:space) { create(:space, user: user, sun_hours_per_day: 6.5) }

  def find(today: april)
    described_class.new(space, today: today).call
  end

  it "returns crops with enough sun that can be sown now, favourite foods first" do
    lettuce = create(:crop, name: "Lettuce", sun_hours_min: 4, sow_from_month: 3, sow_to_month: 9)
    tomato = create(:crop, name: "Tomato", sun_hours_min: 6, sow_from_month: 3, sow_to_month: 5)
    create(:crop, name: "Pepper", sun_hours_min: 8, sow_from_month: 3, sow_to_month: 5) # too little sun
    create(:crop, name: "Kale", sun_hours_min: 4, sow_from_month: 6, sow_to_month: 8)   # wrong season

    expect(find).to eq([tomato, lettuce])
  end

  it "flips the seasons for a space in the southern hemisphere" do
    space.update!(city: "Buenos Aires", latitude: -34.6)
    tomato = create(:crop, name: "Tomato", sun_hours_min: 6, sow_from_month: 4, sow_to_month: 6)

    expect(find(today: Date.new(2027, 12, 10))).to eq([tomato])
    expect(find(today: Date.new(2027, 5, 10))).to be_empty
  end

  it "ignores the month close to the equator" do
    space.update!(city: "Rio de Janeiro", latitude: -22.9)
    tomato = create(:crop, name: "Tomato", sun_hours_min: 6, sow_from_month: 4, sow_to_month: 6)

    expect(find(today: Date.new(2027, 9, 10))).to eq([tomato])
  end

  it "understands sowing seasons that run over New Year" do
    basil = create(:crop, name: "Basil", sun_hours_min: 5, sow_from_month: 9, sow_to_month: 2)

    expect(find(today: Date.new(2027, 1, 15))).to eq([basil])
  end

  describe "soil depth" do
    it "leaves out crops whose roots need more soil than the space has" do
      space.update!(soil_depth: "shallow")
      lettuce = create(:crop, name: "Lettuce", sun_hours_min: 4, min_depth_cm: 15)
      create(:crop, name: "Carrot", sun_hours_min: 4, min_depth_cm: 30)

      expect(find).to eq([lettuce])
    end

    it "doesn't filter when the depth is unknown" do
      carrot = create(:crop, name: "Carrot", sun_hours_min: 4, min_depth_cm: 30)

      expect(find).to eq([carrot])
    end
  end

  # Indoors it is warm all year, but only small herbs and greens fit on a windowsill
  describe "a windowsill" do
    before { space.update!(kind: "windowsill") }

    it "offers herbs and leafy greens in any month" do
      basil = create(:crop, name: "Basil", category: "herb", sun_hours_min: 4, sow_from_month: 4, sow_to_month: 7)
      create(:crop, name: "Tomato", category: "fruit", sun_hours_min: 4, sow_from_month: 3, sow_to_month: 5)

      expect(find(today: Date.new(2027, 12, 10))).to eq([basil])
    end
  end
end
