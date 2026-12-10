require "rails_helper"

RSpec.describe LiveGardenHelper, type: :helper do
  # The "What do the signs mean?" popover: each sign of the drawing shown as itself, with one short line
  describe "#live_garden_legend_items" do
    it "shows the missed-task !, Pick me!, the growth bars, the stages, tapping a plant, low sun and the sky" do
      items = helper.live_garden_legend_items

      expect(items.map { |item| item[:sign] }).to eq(%i[missed pick growth stages tap low_sun sky])
      expect(items).to all(include(:sign, :text))
      expect(items.first[:text]).to eq("A task is waiting. Tap the ! to do it.")
    end

    # Short enough to read at a glance: the sign itself does the explaining
    it "keeps every line short" do
      expect(helper.live_garden_legend_items.map { |item| item[:text].length }).to all(be <= 50)
    end
  end

  describe "#garden_days_text" do
    it "says how long until the harvest" do
      expect(helper.garden_days_text(ready: false, days_left: 37)).to eq("37 days to go")
      expect(helper.garden_days_text(ready: false, days_left: 1)).to eq("1 day to go")
      expect(helper.garden_days_text(ready: true, days_left: 0)).to eq("Harvest-ready")
    end
  end

  describe "#live_garden_head" do
    let(:space) { build(:space, kind: "balcony") }

    it "names the planter, without its length (no measurements on the card)" do
      head = helper.live_garden_head({ view: :planter, ready_count: 0 }, space)

      expect(head).to include(title: "Inside your planter", pill: nil, phone: nil)
    end

    it "says the planter is waiting when nothing grows" do
      expect(helper.live_garden_head({ view: :empty, ready_count: 0 }, space)[:subtitle]).to include("waiting")
    end

    it "names the mini balcony after the space's kind, with the planter's title for phones" do
      head = helper.live_garden_head({ view: :balcony, ready_count: 2 }, space)

      expect(head).to include(title: "Your mini balcony", pill: "2 ready")
      expect(head[:phone]).to include(title: "Inside your planter")
    end
  end

  describe "#live_garden_sky_classes" do
    it "adds the weather and night" do
      expect(helper.live_garden_sky_classes({ sky: :rain, night: true }))
        .to eq("sm-live-garden--rain sm-live-garden--night")
    end
  end

  describe "#garden_drops" do
    it "lets a few drops fall in drizzle and many in a storm" do
      drizzle = helper.garden_drops(:drizzle).size

      expect(drizzle).to be < helper.garden_drops(:rain).size
      expect(helper.garden_drops(:rain).size).to be < helper.garden_drops(:storm).size
      expect(helper.garden_drops(:sun)).to be_empty
    end
  end
end
