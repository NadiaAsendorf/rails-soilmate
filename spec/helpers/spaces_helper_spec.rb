require "rails_helper"

RSpec.describe SpacesHelper, type: :helper do
  describe "#space_choices" do
    it "gives a friendly label for every value of the enum" do
      expect(helper.space_choices(:growing_method).map(&:last)).to eq(Space.growing_methods.keys)
      expect(helper.space_choices(:kind).map(&:last)).to eq(Space.kinds.keys)
      expect(helper.space_choices(:soil_depth).first).to eq(["Shallow (less than 20 cm)", "shallow"])
    end

    it "can add a 'Not sure' choice that saves nothing" do
      expect(helper.space_choices(:wind, not_sure: true).last).to eq(["Not sure", ""])
    end
  end

  it "labels a saved choice" do
    expect(helper.space_choice_label(:growing_method, "raised_bed")).to eq("Raised bed")
  end

  describe "#space_set_up" do
    it "sums up the set-up in a few words" do
      space = build(:space, growing_method: "raised_bed", soil_depth: "deep", covered: true, wind: "windy")

      expect(helper.space_set_up(space)).to eq("Raised bed · Deep soil · Covered from rain · Very windy")
    end

    it "is empty when nothing is known" do
      expect(helper.space_set_up(build(:space))).to eq("")
    end
  end
end
