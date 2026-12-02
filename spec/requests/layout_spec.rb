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

    # New plans start from "My plans", so the menu only links there
    it "offers My plans and My chats, but not New plan, in the account menu" do
      get space_path(space)

      menu = response.body[%r{<ul class="dropdown-menu.*?</ul>}m]
      expect(menu).to include(plans_path, "My plans", chats_path, "My chats")
      expect(menu).not_to include("New plan")
    end

    # On laptops the main links sit in the fixed top bar, next to the bell
    it "puts the main links in the top bar too" do
      get space_path(space)

      top_nav = response.body[%r{<nav class="sm-topnav.*?</nav>}m]
      expect(top_nav).to include(today_path, impact_path)
    end
  end

  it "does not show the AI button to visitors" do
    get root_path

    expect(response.body).not_to include("sm-fab")
  end
end
