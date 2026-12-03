require "rails_helper"

RSpec.describe TasksHelper, type: :helper do
  before { helper.extend(ScreensHelper) } # planting_name
  describe "#task_kind" do
    it "gives each kind of task an icon and a label" do
      expect(helper.task_kind(build(:task, kind: "watering"))).to eq([:droplet, "Watering"])
      expect(helper.task_kind(build(:task, kind: "maintenance"))).to eq([:scissors, "Maintenance"])
      expect(helper.task_kind(build(:task, kind: "weather_alert"))).to eq([:cloud, "Weather"])
      expect(helper.task_kind(build(:task, kind: "care"))).to eq([:sprout, "Care"])
    end

    # Everything the shared task card needs, so Today and the crop page show tasks the same way
    it "builds the task card's locals from a task" do
      planting = create(:planting, crop: create(:crop, name: "Basil"), variety: nil)
      task = create(:task, plan: planting.plan, planting: planting, kind: "watering", title: "Water it")

      locals = helper.task_card_locals(task)

      expect(locals).to include(title: "Water it", kind: "watering", kind_icon: :droplet, kind_label: "Watering",
                                tag: "Basil", tag_path: planting_path(planting), toggle_url: task_path(task),
                                toggle_params: { "task[status]" => "done" }, steps: [])
    end

    it "has an icon for every kind" do
      Task.kinds.each_key do |kind|
        icon, = helper.task_kind(build(:task, kind: kind))
        expect(helper.sm_icon(icon)).to include("<svg")
      end
    end
  end
end
