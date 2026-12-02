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

  it "uses its own banner photo" do
    get space_path(space)

    banner = %r{<img (?=[^>]*class="sm-hero__photo")(?=[^>]*src="/assets/my-space-[0-9a-f]+\.jpg")}
    expect(response.body).to match(banner)
  end

  it "shows the sun hours in the page instead of in the photo banner" do
    get space_path(space)

    expect(response.body).to include("6.5 h sun")
    expect(response.body).not_to include("sm-ring")
  end

  it "offers Log harvest right on the card of a crop that is ready to pick" do
    ready = create(:planting, plan: plan, crop: create(:crop, name: "Basil"), stage: "harvesting")
    growing = create(:planting, plan: plan, crop: create(:crop, name: "Kale"), stage: "growing")

    get space_path(space)

    expect(response.body).to include(new_harvest_path(planting_id: ready.id))
    expect(response.body).not_to include(new_harvest_path(planting_id: growing.id))
  end

  it "no longer shows the weekly dedication or the planter layout (those live elsewhere)" do
    get space_path(space)

    expect(response.body).not_to include("Weekly Dedication", "Modular planter layout")
  end
end
