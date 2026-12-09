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

  # Crops the AI added grow only in their regions; pending ones only for whoever added them
  describe "crops the AI added" do
    let(:brazil) { create(:region, code: "BR") }

    def ai_crop(region, status: "approved")
      create(:crop, :from_ai, status: status, sun_hours_min: 4).tap do |crop|
        create(:crop_region, crop: crop, region: region, sow_from_month: 1, sow_to_month: 12)
      end
    end

    it "offers them in their region, not elsewhere" do
      space.update!(region: brazil)
      jambu = ai_crop(brazil)
      kohlrabi = ai_crop(create(:region, code: "DE"))

      expect(find).to include(jambu)
      expect(find).not_to include(kohlrabi)
    end

    it "doesn't offer someone else's crop that is still waiting for review" do
      space.update!(region: brazil)
      ai_crop(brazil, status: "pending")

      expect(find).to be_empty
    end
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

  # Sweetcorn, raspberries and rhubarb need real ground or a big bed
  describe "garden-only crops" do
    let!(:corn) { create(:crop, name: "Sweetcorn", sun_hours_min: 4, garden_only: true) }

    it "leaves them out on a balcony with pots" do
      space.update!(kind: "balcony", growing_methods: %w[pots])

      expect(find).not_to include(corn)
    end

    it "offers them in a garden, an allotment, or a raised bed or ground bed anywhere" do
      space.update!(kind: "garden")
      expect(find).to include(corn)

      space.update!(kind: "terrace", growing_methods: %w[raised_bed])
      expect(find).to include(corn)
    end

    it "offers them when a balcony has a raised bed next to its pots" do
      space.update!(kind: "balcony", growing_methods: %w[pots raised_bed])

      expect(find).to include(corn)
    end
  end

  it "offers mushroom kits on a windowsill: they need no sun and grow any time" do
    space.update!(kind: "windowsill", sun_hours_per_day: 1)
    mushrooms = create(:crop, name: "Oyster Mushrooms", category: "veg", sun_hours_min: 0,
                              sow_from_month: nil, sow_to_month: nil)

    expect(find).to include(mushrooms)
  end

  # Why a crop can't go in the plan, short enough for a chip ("plant Mar–May")
  describe "#reason_against" do
    def reason(crop, today: april)
      described_class.new(space, today: today).reason_against(crop)
    end

    it "is nil when the crop fits" do
      expect(reason(create(:crop, sun_hours_min: 4, sow_from_month: 3, sow_to_month: 9))).to be_nil
    end

    it "names what is missing" do
      space.update!(soil_depth: "shallow", growing_methods: %w[pots])

      expect(reason(create(:crop, sun_hours_min: 8))).to eq("needs 8 h of sun")
      expect(reason(create(:crop, sun_hours_min: 4, min_depth_cm: 40))).to eq("needs 40 cm of soil")
      expect(reason(create(:crop, sun_hours_min: 4, min_depth_cm: 10, garden_only: true))).to eq("needs a garden bed")
    end

    it "says when it can be planted where the gardener lives" do
      crop = create(:crop, sun_hours_min: 4, min_depth_cm: 10, sow_from_month: 3, sow_to_month: 6)

      expect(reason(crop, today: Date.new(2027, 12, 3))).to eq("plant Mar–Jun")
      space.update!(city: "Buenos Aires", latitude: -34.6)
      expect(reason(crop, today: Date.new(2027, 6, 3))).to eq("plant Sep–Dec")
    end
  end
end
