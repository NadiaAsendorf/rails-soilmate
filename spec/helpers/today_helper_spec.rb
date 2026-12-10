require "rails_helper"

RSpec.describe TodayHelper, type: :helper do
  describe "#crop_task_card_locals" do
    # One card for a crop's tasks on Today: the crop as the title, each task's icon in the corner, each task
    # with its own tick, and every task's steps behind one arrow
    it "builds one crop card's locals from that crop's tasks" do
      planting = create(:planting, crop: create(:crop, name: "Garlic"), variety: nil)
      water = create(:task, plan: planting.plan, planting: planting, kind: "watering", title: "Water the garlic",
                            duration_min: 5)
      mulch = create(:task, plan: planting.plan, planting: planting, kind: "maintenance", title: "Top up the mulch",
                            duration_min: 10, status: "done")
      create(:guide_step, task: mulch, title: "Spread 3 cm of straw")

      locals = helper.crop_task_card_locals([water, mulch])

      expect(locals).to include(title: "Garlic", minutes: 15, done: false, tag_path: planting_path(planting))
      expect(locals[:kinds].map(&:first)).to eq(%w[watering maintenance])
      expect(locals[:tasks].map { |task| task[:title] }).to eq(["Water the garlic", "Top up the mulch"])
      expect(locals[:tasks].last).to include(done: true, toggle_url: task_path(mulch))
      expect(locals[:tasks].last[:steps].first[:title]).to eq("Spread 3 cm of straw")
    end
  end
end
