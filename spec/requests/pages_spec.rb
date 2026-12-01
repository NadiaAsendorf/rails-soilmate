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
end
