require "rails_helper"

RSpec.describe "Today", type: :request do
  let(:user) { create(:user) }
  let(:plan) { create(:plan, space: create(:space, user: user)) }

  before { sign_in user }

  it "reminds me to log a harvest for crops that are ready to pick" do
    ready = create(:planting, plan: plan, crop: create(:crop, name: "Basil"), stage: "harvesting")
    create(:planting, plan: plan, crop: create(:crop, name: "Kale"), stage: "growing")

    get root_path

    expect(response.body).to include("Ready to pick", "Basil")
    harvest_link = Regexp.escape(new_harvest_path(planting_id: ready.id))
    expect(response.body).to match(/<a (?=[^>]*sm-btn--pop)(?=[^>]*href="#{harvest_link}")/)
  end

  it "doesn't show the reminder when nothing is ready" do
    create(:planting, plan: plan, stage: "growing")

    get root_path

    expect(response.body).not_to include("Ready to pick")
  end
end
