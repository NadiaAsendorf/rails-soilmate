require "rails_helper"

RSpec.describe "My Space", type: :request do
  let(:user) { create(:user) }
  let(:space) { create(:space, user: user, sun_hours_per_day: 6.5) }
  let(:plan) { create(:plan, space: space) }

  before { sign_in user }

  it "opens each crop's own page from its card, with a coloured stage" do
    planting = create(:planting, plan: plan, crop: create(:crop, name: "Basil"), stage: "harvesting")

    get space_path(space)

    expect(response.body).to include(planting_path(planting), "Ready to pick", "sm-pill--pop")
  end

  it "shows the sun hours in the page instead of in the photo banner" do
    get space_path(space)

    expect(response.body).to include("6.5 h sun")
    expect(response.body).not_to include("sm-ring")
  end
end
