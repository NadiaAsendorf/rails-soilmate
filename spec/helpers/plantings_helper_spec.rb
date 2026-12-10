require "rails_helper"

RSpec.describe PlantingsHelper, type: :helper do
  describe "#planting_badge" do
    it "shows the stage while the plant is fine, and its health when it isn't" do
      planting = build(:planting, stage: "harvesting", stage_chosen: true)
      expect(helper.planting_badge(planting)).to eq(["Ready to pick", :spark])

      planting.health = "struggling"
      expect(helper.planting_badge(planting)).to eq(["Has issues", :warn])

      planting.health = "died"
      expect(helper.planting_badge(planting)).to eq(["Died", :solid])
    end
  end

  describe "#planting_badge with the stage the days give" do
    it "shows the stage from the days when nothing was picked by hand" do
      planting = build(:planting, planted_on: Date.today - 2, expected_harvest_on: Date.today + 98)

      expect(helper.planting_badge(planting)).to eq(["Seedling", :outline])
    end
  end

  describe "#planting_status_options" do
    it "starts with Follow the days, then the stages and the health" do
      options = helper.planting_status_options

      expect(options["Growth"].first).to eq(["Follow the days (automatic)", "auto"])
      expect(options["Growth"].map(&:last)).to include("seedling", "harvesting")
      expect(options["How it's doing"].map(&:last)).to eq(%w[struggling died])
    end
  end

  # The crop page's growing guide as a learning path (components/learning_path)
  describe "#learning_path_locals" do
    let(:crop) do
      create(:crop, name: "Swiss Chard", how_to_sow: "Sow thinly.", watering: "Keep moist.", ready_sign: "Big leaves.")
    end
    let(:planting) { create(:planting, crop: crop) }

    def locals = helper.learning_path_locals(planting, CropLessons.new(crop, nil))

    it "gives each lesson an icon, whether it's learned, and its Got it link" do
      planting.learn!("sow")

      sow, watering, ready = locals[:lessons]
      expect(sow).to include(key: "sow", title: "How to sow", icon: :sprout, done: true, current: false)
      expect(watering).to include(key: "watering", icon: :droplet, done: false, current: true, # the next one to learn
                                  path: planting_lesson_path(planting, "watering"))
      expect(ready).to include(done: false, current: false)
    end

    # The highlight (lime border and button) follows the gardener: the lesson after the one they just learned
    it "highlights the lesson right after the one just learned, even further down" do
      planting.learn!("watering") # skipped how to sow

      expect(locals[:lessons].map { |lesson| [lesson[:key], lesson[:current]] })
        .to eq([["sow", false], ["watering", false], ["ready", true]])
    end

    it "goes back to the first lesson left when everything after the last one is learned" do
      planting.learn!("ready") # the last lesson, how to sow and watering still to learn

      expect(locals[:lessons].find { |lesson| lesson[:current] }[:key]).to eq("sow")
    end

    it "counts the lessons learned" do
      planting.learn!("sow")

      expect(locals).to include(done: 1, total: 3, percent: 33, badge: nil)
    end

    it "gives the expert badge once every lesson is learned" do
      %w[sow watering ready].each { |lesson| planting.learn!(lesson) }

      expect(locals).to include(done: 3, total: 3, percent: 100, badge: "Swiss chard expert")
    end
  end
end
