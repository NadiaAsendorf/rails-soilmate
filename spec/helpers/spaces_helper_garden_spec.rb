require "rails_helper"

# The layout picture's blocks for components/garden_layout: each crop's photo, stage and growth
RSpec.describe SpacesHelper, type: :helper do
  before { helper.extend(ScreensHelper) } # crop_photo, stage_label
  describe "#garden_layout_blocks" do
    it "adds each crop's photo, page, stage and growth to its block, and leaves the free block plain" do
      planting = create(:planting, crop: create(:crop, name: "Kale"), stage: "growing")
      layout = { blocks: [{ name: "Kale", planting_id: planting.id, stage: "growing", free: false },
                          { name: "Free", free: true }] }
      crops = [{ planting: planting, percent: 40, days_left: 10 }]

      kale, free = helper.garden_layout_blocks(layout, crops)

      expect(kale).to include(photo: helper.crop_photo(planting.crop), path: planting_path(planting),
                              stage_text: "Growing", percent: 40)
      expect(free).to eq(name: "Free", free: true)
    end
  end
end
