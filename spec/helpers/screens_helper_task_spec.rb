require "rails_helper"

RSpec.describe ScreensHelper, type: :helper do
  describe "#task_kind" do
    it "gives each kind of task an icon and a label" do
      expect(helper.task_kind(build(:task, kind: "watering"))).to eq([:droplet, "Watering"])
      expect(helper.task_kind(build(:task, kind: "maintenance"))).to eq([:scissors, "Maintenance"])
      expect(helper.task_kind(build(:task, kind: "weather_alert"))).to eq([:cloud, "Weather"])
      expect(helper.task_kind(build(:task, kind: "care"))).to eq([:sprout, "Care"])
    end

    it "has an icon for every kind" do
      Task.kinds.each_key do |kind|
        icon, = helper.task_kind(build(:task, kind: kind))
        expect(helper.sm_icon(icon)).to include("<svg")
      end
    end
  end
end
