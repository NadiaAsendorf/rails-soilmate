require "rails_helper"

# Things every page shows: the navbar and the floating "Ask Soilmate" button
RSpec.describe "Layout", type: :request do
  let(:user) { create(:user) }
  let(:plan) { create(:plan, space: create(:space, user: user)) }

  context "when logged in" do
    before { sign_in user }

    it "has a New plan button in the navbar" do
      get plan_path(plan)

      expect(response.body).to include("New plan", new_plan_path)
    end

    it "has a floating Ask Soilmate button that starts a chat" do
      get plan_path(plan)

      expect(response.body).to include('id="ask-soilmate-button"', "Ask Soilmate")
      expect(response.body).to include(%(action="#{chats_path}"))
    end

    it "hides the floating button on chat pages, where you are already chatting" do
      get chats_path

      expect(response.body).not_to include('id="ask-soilmate-button"')
    end
  end

  it "does not show the floating button to visitors" do
    get root_path

    expect(response.body).not_to include('id="ask-soilmate-button"')
  end
end
