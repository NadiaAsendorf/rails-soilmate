require "rails_helper"

RSpec.describe TasksHelper, type: :helper do
  before { helper.extend(ScreensHelper) } # planting_name
  describe "#task_kind" do
    it "gives each kind of task an icon and a label" do
      expect(helper.task_kind(build(:task, kind: "watering"))).to eq([:droplet, "Watering"])
      expect(helper.task_kind(build(:task, kind: "maintenance"))).to eq([:wrench, "Maintenance"])
      expect(helper.task_kind(build(:task, kind: "weather_alert"))).to eq([:cloud, "Weather"])
      expect(helper.task_kind(build(:task, kind: "care"))).to eq([:sprout, "Care"])
    end

    # Scissors only mean picking (orange); maintenance has its own tool icon
    it "gives picking tasks the harvest scissors" do
      task = build(:task, kind: "care", title: "Is your basil ready to pick?")

      expect(helper.task_kind(task)).to eq([:scissors, "Harvest"])
      expect(helper.task_kind_key(task)).to eq("harvest")
    end

    # The card stays calm: only "Weather alert", never the time of day or "Important"
    it "has no time-of-day or Important badge" do
      expect(helper.task_badge(build(:task, time_of_day: "morning"))).to eq([nil, nil])
      expect(helper.task_badge(build(:task, priority: "important"))).to eq([nil, nil])
      expect(helper.task_badge(build(:task, kind: "weather_alert"))).to eq(["Weather alert", :warn])
    end

    # The supplies task opens to the plan's shopping list as it is now (one step per thing to buy), not the
    # line of text saved when the plan was made
    it "gives the supplies task the plan's shopping list as its steps" do
      planting = create(:planting, crop: create(:crop, name: "Basil"), variety: nil)
      task = create(:task, plan: planting.plan, planting: nil, title: Task::SUPPLIES_TITLE)
      create(:guide_step, task: task, title: "Seeds and plants")

      steps = helper.task_steps(task)

      expect(steps.map { |step| step[:title] }).to include("Basil", "Watering can")
      expect(steps.find { |step| step[:title] == "Watering can" }).to include(body: "1")
      expect(steps.map { |step| step[:title] }).not_to include("Seeds and plants")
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

  it "leaves the day out of a row's meta when the list is already grouped by day" do
    task = create(:task, due_on: Date.yesterday)

    expect(helper.task_row_locals(task, show_day: false)[:meta]).not_to include("Yesterday")
  end

  # Today's Missed rows: the crop's photo and "open=missed" so the fold stays open after ticking
  describe "#missed_row_locals" do
    it "adds the photo and keeps the Missed fold open, with no Skip" do
      planting = create(:planting, crop: create(:crop, name: "Radish"))
      task = create(:task, plan: planting.plan, planting: planting, due_on: Date.yesterday)

      locals = helper.missed_row_locals(task)

      expect(locals[:photo]).to be_present
      expect(locals[:toggle_params]).to include("open" => "missed")
      expect(locals).not_to have_key(:skip_params)
    end
  end

  # The little celebration when a task is ticked done (task_done_controller.js)
  describe "#task_done_form" do
    it "plays it when marking a task done" do
      expect(helper.task_done_form(false))
        .to eq(data: { controller: "task-done", action: "submit->task-done#celebrate" })
    end

    it "doesn't when undoing a done task" do
      expect(helper.task_done_form(true)).to eq({})
    end
  end
end
