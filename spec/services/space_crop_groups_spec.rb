require "rails_helper"

RSpec.describe SpaceCropGroups do
  let(:user) { create(:user) }

  it "lists the growing crops of each space that has an active plan, in the given order" do
    rooftop = create(:space, user: user, name: "Rooftop")
    garden = create(:space, user: user, name: "Garden")
    create(:space, user: user, name: "Empty corner") # no plan
    radish = create(:planting, plan: create(:plan, space: rooftop))
    kale = create(:planting, plan: create(:plan, space: garden))

    groups = described_class.new([rooftop, garden, Space.find_by(name: "Empty corner")]).call

    expect(groups.map { |group| group[:space] }).to eq([rooftop, garden])
    expect(groups.first[:crops].first).to include(planting: radish, percent: a_kind_of(Integer))
    expect(groups.last[:crops].first[:planting]).to eq(kale)
  end
end
