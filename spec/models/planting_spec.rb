require "rails_helper"

RSpec.describe Planting, type: :model do
  it "has a valid factory" do
    expect(build(:planting)).to be_valid
  end

  describe "associations" do
    it { should belong_to(:plan) }
    it { should belong_to(:crop) }
    it { should have_many(:tasks).dependent(:destroy) }
    it { should have_many(:harvests).dependent(:destroy) }
    it { should have_many(:chats).dependent(:nullify) }
  end

  describe "enums" do
    it do
      should define_enum_for(:stage)
        .with_values(seedling: "seedling", growing: "growing", fruiting: "fruiting",
                     harvesting: "harvesting", done: "done")
        .backed_by_column_of_type(:string)
        .with_default("seedling")
        .validating
    end

    # How it's doing, apart from how far it has grown
    it do
      should define_enum_for(:health)
        .with_values(healthy: "healthy", struggling: "struggling", died: "died")
        .backed_by_column_of_type(:string)
        .with_default("healthy")
        .validating
    end
  end

  # The stage follows the days, like the growth bar, until the gardener picks one
  describe "#growth_stage" do
    let(:today) { Date.new(2026, 6, 1) }
    let(:leafy) { create(:crop, category: "leafy") }
    let(:tomato) { create(:crop, category: "fruit") }

    # A crop planted 100 days before its harvest, now `percent`% of the way there
    def planting_at(percent, crop: leafy, **attributes)
      start = today - percent
      build(:planting, crop: crop, planted_on: start, expected_harvest_on: start + 100, **attributes)
    end

    it "is a seedling for the first quarter of the way" do
      expect(planting_at(0).growth_stage(today)).to eq("seedling")
      expect(planting_at(24).growth_stage(today)).to eq("seedling")
    end

    it "is growing after that" do
      expect(planting_at(25).growth_stage(today)).to eq("growing")
      expect(planting_at(80).growth_stage(today)).to eq("growing")
    end

    it "is fruiting from 60% for fruit crops (tomatoes, strawberries...)" do
      expect(planting_at(59, crop: tomato).growth_stage(today)).to eq("growing")
      expect(planting_at(60, crop: tomato).growth_stage(today)).to eq("fruiting")
    end

    it "is harvest-ready on its expected harvest day" do
      expect(planting_at(100).growth_stage(today)).to eq("harvesting")
      expect(planting_at(130, crop: tomato).growth_stage(today)).to eq("harvesting")
    end

    it "keeps a stage the gardener picked, and a finished crop" do
      expect(planting_at(80, stage: "seedling", stage_chosen: true).growth_stage(today)).to eq("seedling")
      expect(planting_at(10, stage: "done").growth_stage(today)).to eq("done")
    end

    it "stays a seedling without dates" do
      expect(build(:planting, planted_on: nil).growth_stage(today)).to eq("seedling")
    end
  end

  describe "#growth_percent" do
    it "is how far it is from planting day to the expected harvest, 0 to 100" do
      planting = build(:planting, planted_on: Date.new(2026, 6, 1), expected_harvest_on: Date.new(2026, 6, 11))

      expect(planting.growth_percent(Date.new(2026, 6, 4))).to eq(30)
      expect(planting.growth_percent(Date.new(2026, 7, 1))).to eq(100)
      expect(build(:planting, expected_harvest_on: nil).growth_percent).to eq(0)
    end
  end

  # One dropdown on the crop page sets either the stage or the health (Planting#status=)
  describe "#status" do
    let(:planting) { create(:planting, stage: "growing") }

    it "is the stage while the plant is fine" do
      expect(planting.status).to eq("growing")
    end

    it "marks issues or death, keeping the stage" do
      planting.update!(status: "struggling")
      expect(planting).to have_attributes(health: "struggling", stage: "growing", status: "struggling")

      planting.update!(status: "died")
      expect(planting).to have_attributes(health: "died", stage: "growing", status: "died")
    end

    it "shows the stage the days give while nothing was picked" do
      fresh = create(:planting, planted_on: Date.today - 40, expected_harvest_on: Date.today + 60)

      expect(fresh.status).to eq("growing")
    end

    it "remembers a stage picked by hand, and goes back to following the days with auto" do
      planting.update!(status: "fruiting")
      expect(planting).to have_attributes(stage: "fruiting", stage_chosen: true)

      planting.update!(status: "auto")
      expect(planting.stage_chosen).to be(false)
      expect(planting.status).to eq(planting.growth_stage)
    end

    it "is fine again when a stage is chosen" do
      planting.update!(status: "struggling")

      planting.update!(status: "harvesting")

      expect(planting).to have_attributes(health: "healthy", stage: "harvesting")
    end

    it "refuses something that's neither a stage nor a health" do
      planting.status = "flying"

      expect(planting).not_to be_valid
    end
  end

  # A plant that died needs no more care
  it "skips its open tasks when it dies, keeping the finished ones" do
    planting = create(:planting)
    open_task = create(:task, plan: planting.plan, planting: planting, status: "pending")
    finished = create(:task, plan: planting.plan, planting: planting, status: "done")

    planting.update!(status: "died")

    expect(open_task.reload).to be_skipped
    expect(finished.reload).to be_done
  end

  describe "validations" do
    it { should validate_numericality_of(:area_m2).is_greater_than(0).allow_nil }
  end

  describe "#display_name" do
    it "shows the crop and the plan it belongs to, for dropdowns" do
      planting = build(:planting, crop: build(:crop, name: "Basil"), plan: build(:plan, title: "Balcony garden"))

      expect(planting.display_name).to eq("Basil (Balcony garden)")
    end
  end

  # The growing guide on the crop page is a learning path: "Got it" on each lesson
  describe "lessons learned" do
    let(:planting) { create(:planting) }

    it "starts with nothing learned" do
      expect(planting.learned_lessons).to eq([])
      expect(planting.learned?("sow")).to be(false)
    end

    it "remembers a lesson once, however often it's ticked" do
      planting.learn!("sow")
      planting.learn!("sow")

      expect(planting.reload.learned_lessons).to eq(["sow"])
      expect(planting.learned?("sow")).to be(true)
    end

    it "only accepts the guide's lessons" do
      expect { planting.learn!("flying") }.to raise_error(ActiveRecord::RecordInvalid)
    end
  end
end
