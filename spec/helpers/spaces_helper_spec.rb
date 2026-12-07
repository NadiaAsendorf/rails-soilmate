require "rails_helper"

RSpec.describe SpacesHelper, type: :helper do
  describe "#space_choices" do
    it "gives a friendly label for every value of the enum" do
      expect(helper.space_choices(:growing_method).map(&:last)).to eq(Space::GROWING_METHODS)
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

  describe "#growing_methods_label" do
    it "lists every way the space is grown, or nothing when none is chosen" do
      expect(helper.growing_methods_label(%w[pots raised_bed])).to eq("Pots & planters, Raised bed")
      expect(helper.growing_methods_label([])).to be_nil
    end
  end
end
