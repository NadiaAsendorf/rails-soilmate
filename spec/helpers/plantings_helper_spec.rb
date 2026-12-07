require "rails_helper"

RSpec.describe PlantingsHelper, type: :helper do
  describe "#planting_badge" do
    it "shows the stage while the plant is fine, and its health when it isn't" do
      planting = build(:planting, stage: "harvesting")
      expect(helper.planting_badge(planting)).to eq(["Ready to pick", :spark])

      planting.health = "struggling"
      expect(helper.planting_badge(planting)).to eq(["Has issues", :warn])

      planting.health = "died"
      expect(helper.planting_badge(planting)).to eq(["Died", :solid])
    end
  end
end
