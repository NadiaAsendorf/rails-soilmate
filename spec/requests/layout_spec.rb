require "rails_helper"

# The app shell every signed-in screen shares (Forest Glass): the floating
# "Ask Soilmate AI" button and the account menu in the top bar.
RSpec.describe "Layout", type: :request do
  let(:user) { create(:user) }
  let(:space) { create(:space, user: user) }

  context "when logged in" do
    before { sign_in user }

    it "has a floating Ask Soilmate AI button that starts a chat" do
      get space_path(space)

      expect(response.body).to include("sm-fab", 'aria-label="Ask Soilmate AI"')
      expect(response.body).to include(%(action="#{chats_path}"))
    end

    it "offers New plan and My chats in the account menu" do
      get space_path(space)

      expect(response.body).to include(new_plan_path, "New plan", chats_path, "My chats", edit_profile_path, "Profile")
    end
  end

  it "does not show the AI button to visitors" do
    get root_path

    expect(response.body).not_to include("sm-fab")
  end
end
