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

  it "understands sowing seasons that run over New Year" do
    basil = create(:crop, name: "Basil", sun_hours_min: 5, sow_from_month: 9, sow_to_month: 2)

    expect(find(today: Date.new(2027, 1, 15))).to eq([basil])
  end
end
