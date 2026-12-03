require "rails_helper"

RSpec.describe MySpaceOverview do
  let(:user) { create(:user) }
  let(:today) { Date.new(2027, 4, 10) }
  let(:balcony) { create(:space, user: user, name: "Balcony") }
  let(:rooftop) { create(:space, user: user, name: "Rooftop") }
  let(:balcony_plan) { create(:plan, space: balcony) }

  subject(:overview) { described_class.new([balcony, rooftop], today: today).call }

  it "sums up each space in the given order, with or without a plan" do
    basil = create(:planting, plan: balcony_plan)

    first, second = overview[:spaces]
    expect(first).to include(space: balcony, plan: balcony_plan)
    expect(first[:overview][:crops].first[:planting]).to eq(basil)
    expect(second).to include(space: rooftop, plan: nil, planning_chat: nil)
  end

  it "finds the planning chat the plan was approved in" do
    chat = create(:chat, user: user, kind: "planning", space: balcony, plan: balcony_plan)

    expect(overview[:spaces].first[:planning_chat]).to eq(chat)
  end

  it "lists the next tasks of all spaces together, soonest first" do
    rooftop_plan = create(:plan, space: rooftop)
    later = create(:task, plan: balcony_plan, due_on: today + 2)
    sooner = create(:task, plan: rooftop_plan, due_on: today)

    expect(overview[:upcoming_tasks]).to eq([sooner, later])
  end
end
