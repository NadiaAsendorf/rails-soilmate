require "rails_helper"

# The Devise screens: sign up, log in, log out, forgot password and reset password.
RSpec.describe "Authentication", type: :request do
  describe "sign up" do
    # The page should use the Forest Glass hero and ask for the first name
    it "shows the sign up page with a first name field" do
      get new_user_registration_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Create your account", "First name", "sm-hero")
    end

    # Devise ignores extra fields unless we allow them, so we check first_name is saved
    it "saves the first name of the new user" do
      post user_registration_path, params: {
        user: { first_name: "Ana", email: "ana@example.com", password: "123456", password_confirmation: "123456" }
      }

      expect(User.last.first_name).to eq("Ana")
    end
  end

  describe "log in" do
    # The page should link to sign up and to forgot password
    it "shows the Welcome back page with links to sign up and reset password" do
      get new_user_session_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Welcome back", new_user_registration_path, new_user_password_path)
    end
  end

  describe "log out" do
    # After logging out, the user lands on the Welcome back (log in) page
    it "redirects to the Welcome back page" do
      sign_in create(:user)

      delete destroy_user_session_path

      # 303 "see other" is the status Turbo needs to follow the redirect
      expect(response).to have_http_status(:see_other)
      expect(response).to redirect_to(new_user_session_path)

      follow_redirect!
      expect(response.body).to include("Welcome back")
    end
  end

  describe "forgot password" do
    # The page should have a way back to log in
    it "shows the forgot password page" do
      get new_user_password_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Forgot your password?", new_user_session_path)
    end

    # The link in the reset email opens the "choose a new password" page
    it "shows the new password page from the email link" do
      token = create(:user).send_reset_password_instructions

      get edit_user_password_path(reset_password_token: token)

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Choose a new password")
    end
  end
end
