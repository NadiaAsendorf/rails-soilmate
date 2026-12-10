require "rails_helper"

RSpec.describe ChatInstructions do
  let(:today) { Date.new(2027, 4, 10) }
  let(:user) { create(:user, first_name: "Elena") }
  let(:space) { create(:space, user: user, name: "Berlin Balcony") }
  let(:plan) { create(:plan, space: space, title: "Spring Cycle") }
  let(:basil) do
    create(:planting, plan: plan, crop: create(:crop, name: "Basil", category: "herb"),
                      planted_on: Date.new(2027, 3, 1), expected_harvest_on: Date.new(2027, 7, 1))
  end

  def instructions_for(chat)
    described_class.new(chat, today: today).to_s
  end

  it "explains who Soilmate is and how to answer" do
    text = instructions_for(create(:chat, user: user))

    expect(text).to include("You are Soilmate")
    expect(text).to include("beginner")
  end

  it "asks for plain text, because the chat page does not render Markdown" do
    expect(instructions_for(create(:chat, user: user))).to include("without Markdown")
  end

  it "describes the gardener and their space" do
    space
    text = instructions_for(create(:chat, user: user))

    expect(text).to include("Elena", "Berlin Balcony")
  end

  # Asked about nightclubs in Rotterdam, it should steer back to the garden instead of answering
  it "only answers gardening questions and brings the gardener back on track" do
    text = instructions_for(create(:chat, user: user))

    expect(text).to include("Only answer questions about growing plants",
                            "do not answer it", "one short friendly sentence",
                            "ask what they would like to")
  end

  # The stage the days give (40 of 122 days: growing), not the "seedling" it started as
  it "lists what is growing in the active plan" do
    basil
    text = instructions_for(create(:chat, user: user))

    expect(text).to include('Active plan "Spring Cycle"', "Basil (growing, planted on 1 March 2027)")
  end

  it "lists today's tasks" do
    create(:task, plan: plan, planting: basil, title: "Water the basil", due_on: today)
    create(:task, plan: plan, title: "Next week's job", due_on: today + 7)

    text = instructions_for(create(:chat, user: user))

    expect(text).to include("Water the basil (pending)")
    expect(text).not_to include("Next week's job")
  end

  it "focuses on the planting when the chat is about one" do
    text = instructions_for(create(:chat, user: user, planting: basil))

    expect(text).to include("This conversation is about their Basil")
  end

  # Chosen on the crop page ("Has issues"), which opens this chat: the AI should help find the cause
  it "says when the plant has issues" do
    basil.update!(status: "struggling")

    text = instructions_for(create(:chat, user: user, planting: basil))

    expect(text).to include("Basil (growing, has issues").or include("Basil (seedling, has issues")
  end

  it "still works for a gardener without a space" do
    text = instructions_for(create(:chat, user: user))

    expect(text).to include("has not described their growing space yet")
  end
end
