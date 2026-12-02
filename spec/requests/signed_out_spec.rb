require "rails_helper"

# The "You're signed out" page shown right after logging out
RSpec.describe "Signed out page", type: :request do
  let(:user) { create(:user) }

  it "is where users land after signing out" do
    sign_in user

    delete destroy_user_session_path

    expect(response).to redirect_to(signed_out_path)
  end

  it "shows the goodbye message with links back in" do
    get signed_out_path

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("You're signed out")
    expect(response.body).to include(new_user_session_path)
    expect(response.body).to include(new_user_registration_path)
  end

  it "sends a logged-in user to the Today screen" do
    sign_in user

    get signed_out_path

    expect(response).to redirect_to(today_path)
  end
end
