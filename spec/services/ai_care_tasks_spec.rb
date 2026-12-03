require "rails_helper"

RSpec.describe AiCareTasks do
  let(:today) { Date.new(2027, 4, 10) } # a Saturday
  let(:user) { create(:user, weekly_minutes: 30, care_style: "weekend_batch") }
  let(:plan) { create(:plan, space: create(:space, user: user, name: "Berlin Balcony")) }
  let(:basil) { create(:crop, name: "Basil", care_tip: "Pinch off the top pair of leaves every week.") }
  let!(:planting) { create(:planting, plan: plan, crop: basil, planted_on: today, container: "pot") }

  # A pretend AI chat that answers with `ai_answer`
  let(:ai_task) do
    {
      "crop" => "Basil", "title" => "Pinch out the basil tips", "description" => "Makes it bushier.",
      "day" => 7, "time_of_day" => "morning", "duration_min" => 5, "priority" => "normal",
      "kind" => "maintenance", "tools_required" => "clean scissors",
      "steps" => [
        { "title" => "Find the top pair", "body" => "Look for the newest pair of leaves.",
          "callout_kind" => "none", "callout_text" => "" },
        { "title" => "Pinch", "body" => "Pinch just above a leaf pair.",
          "callout_kind" => "tip", "callout_text" => "Eat what you pinch!" }
      ]
    }
  end
  let(:ai_answer) { { "tasks" => [ai_task] } }
  let(:fake_chat) { instance_double(RubyLLM::Chat) }

  before do
    allow(RubyLLM.config).to receive(:openai_api_key).and_return("test-key")
    allow(RubyLLM).to receive(:chat).and_return(fake_chat)
    allow(fake_chat).to receive_messages(with_instructions: fake_chat, with_schema: fake_chat)
    allow(fake_chat).to receive(:ask) { instance_double(RubyLLM::Message, parsed: ai_answer) }
  end

  subject(:tasks) { described_class.new(plan, [planting], today: today).call }

  it "turns the AI's answer into tasks with guide steps" do
    first_step = { title: "Find the top pair", body: "Look for the newest pair of leaves.",
                   callout_kind: nil, callout_text: nil }
    second_step = { title: "Pinch", body: "Pinch just above a leaf pair.",
                    callout_kind: "tip", callout_text: "Eat what you pinch!" }

    expected = {
      planting: planting, title: "Pinch out the basil tips", description: "Makes it bushier.",
      due_on: today + 7, time_of_day: "morning", duration_min: 5, priority: "normal",
      kind: "maintenance", tools_required: "clean scissors", steps: [first_step, second_step]
    }

    expect(tasks).to eq([expected])
  end

  it "tells the AI about the gardener's time, care style, today and the crops" do
    tasks

    expect(fake_chat).to have_received(:with_instructions)
      .with(a_string_including("30 minutes a week", "weekend batch", "Saturday 10 April 2027", "Basil",
                               "Pinch off the top pair of leaves every week."))
  end

  describe "keeping the answer safe" do
    it "skips tasks for crops that aren't in the plan" do
      ai_answer["tasks"] << ai_task.merge("crop" => "Moon Melon")

      expect(tasks.size).to eq(1)
    end

    it "skips tasks outside the next three weeks" do
      ai_answer["tasks"] << ai_task.merge("day" => 40) << ai_task.merge("day" => -2)

      expect(tasks.size).to eq(1)
    end

    it "uses safe defaults for values we don't know" do
      ai_answer["tasks"] = [ai_task.merge("kind" => "weather_alert", "priority" => "urgent",
                                          "time_of_day" => "midnight", "duration_min" => 500)]

      expect(tasks.first).to include(kind: "care", priority: "normal", time_of_day: "anytime", duration_min: 10)
    end
  end

  describe "returns nil so the rules are used instead" do
    it "when the AI service fails" do
      allow(fake_chat).to receive(:ask).and_raise(RubyLLM::ServiceUnavailableError)

      expect(tasks).to be_nil
    end

    it "when there is no API key, without calling the AI" do
      allow(RubyLLM.config).to receive(:openai_api_key).and_return(nil)

      expect(tasks).to be_nil
      expect(RubyLLM).not_to have_received(:chat)
    end

    it "when no usable task is left" do
      ai_answer["tasks"] = [ai_task.merge("crop" => "Moon Melon")]

      expect(tasks).to be_nil
    end
  end

  it "is saved by CareTaskPlanner instead of the rules when it answers" do
    CareTaskPlanner.new(plan, today: today).call

    pinch = plan.tasks.find_by(title: "Pinch out the basil tips")
    expect(plan.tasks.pluck(:title)).not_to include("Water the basil") # no rule-based care
    expect(pinch.guide_steps.pluck(:title)).to eq(["Find the top pair", "Pinch"])
  end
end
