require "rails_helper"

RSpec.describe ScreensHelper, type: :helper do
  describe "#season_caption" do
    it "names the season in the north" do
      space = build(:space, latitude: 52.52)

      expect(helper.season_caption(space, date: Date.new(2026, 12, 10))).to eq("Winter Cycle")
    end

    it "flips the season south of the tropics" do
      space = build(:space, latitude: -23.55 - 1)

      expect(helper.season_caption(space, date: Date.new(2026, 12, 10))).to eq("Summer Cycle")
    end

    # Barichara, Colombia: no winter or summer near the equator, crops grow all year
    it "says year-round in the tropics" do
      space = build(:space, latitude: 6.63)

      expect(helper.season_caption(space, date: Date.new(2026, 12, 10))).to eq("Year-round Cycle")
    end
  end
end
