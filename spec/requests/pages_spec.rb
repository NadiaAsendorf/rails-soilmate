require "rails_helper"

# Public pages must load without Pundit getting in the way
RSpec.describe "Public pages", type: :request do
  it "shows the home page to visitors" do
    get root_path

    expect(response).to have_http_status(:ok)
  end

  it "shows the login page" do
    get new_user_session_path

    expect(response).to have_http_status(:ok)
  end

  it "shows the sign up page" do
    get new_user_registration_path

    expect(response).to have_http_status(:ok)
  end

  describe "landing page links" do
    before { get root_path }

    it "has no dead links left" do
      expect(response.body).not_to include('href="#"')
    end

    it "sends Log in and Sign up to the right pages" do
      expect(response.body).to include(%(href="#{new_user_session_path}"), %(href="#{new_user_registration_path}"))
    end

    it "lets Start growing open the sign up page" do
      expect(response.body.scan(%(href="#{new_user_registration_path}")).size).to be >= 3 # nav, hero and goal
    end

    it "scrolls the navbar links to their sections" do
      %w[how why us].each do |section|
        expect(response.body).to include(%(href="##{section}"), %(id="#{section}"))
      end
    end
  end
end
