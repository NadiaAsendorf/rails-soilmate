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

  # The simplified layout picture for each space's card (GardenLayout), nil without crops
  it "adds each space's layout picture" do
    create(:planting, plan: balcony_plan, area_m2: 1)

    first, second = overview[:spaces]
    expect(first[:layout][:blocks].first[:area_m2]).to eq(1)
    expect(second[:layout]).to be_nil
  end

  it "finds the planning chat the plan was approved in" do
    chat = create(:chat, user: user, kind: "planning", space: balcony, plan: balcony_plan)

    expect(overview[:spaces].first[:planning_chat]).to eq(chat)
  end
end
