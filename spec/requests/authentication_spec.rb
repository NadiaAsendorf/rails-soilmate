require "rails_helper"

# The Devise screens: sign up, log in, log out, forgot password and reset password.
RSpec.describe "Authentication", type: :request do
  describe "sign up" do
    # The page should look like the landing page and ask for the first name
    it "shows the sign up page with a first name field" do
      get new_user_registration_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Create your account", "First name")
    end

    # Same photo and navigation as the landing page, with a button to switch to log in
    it "looks like the landing page, with a Log in button in the navigation" do
      get new_user_registration_path

      expect(response.body).to match(%r{<img[^>]*src="/assets/landing-hero-[0-9a-f]+\.jpg"})
      expect(response.body).to include("sm-auth__nav", new_user_session_path)
    end

    # Devise ignores extra fields unless we allow them, so we check first_name is saved
    it "saves the first name of the new user" do
      post user_registration_path, params: {
        user: { first_name: "Ana", email: "ana@example.com",
                password: "Soilmate123!", password_confirmation: "Soilmate123!" }
      }

      expect(User.last.first_name).to eq("Ana")
    end

    # The password rules are listed under the field and checked live (password_rules_controller.js)
    it "lists the password rules under the password field" do
      get new_user_registration_path

      expect(response.body).to include('data-controller="password-rules"', "At least 8 characters",
                                       "One uppercase letter", "One symbol")
    end

    it "refuses a weak password and explains what is missing" do
      post user_registration_path, params: {
        user: { first_name: "Ana", email: "ana@example.com", password: "123456", password_confirmation: "123456" }
      }

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("at least 8 characters")
      expect(User.find_by(email: "ana@example.com")).to be_nil
    end
  end

  describe "reset password" do
    it "also lists the password rules" do
      token = create(:user).send_reset_password_instructions

      get edit_user_password_path(reset_password_token: token)

      expect(response.body).to include('data-controller="password-rules"', "At least 8 characters")
    end
  end

  describe "log in" do
    # The bell's panel and the side panel load pages in the background (Turbo Frames). If one of those
    # hits a signed-out session, logging in must still land on Today, not on that background page.
    it "lands on Today, not on a page a background frame asked for" do
      user = create(:user)
      get notifications_path, headers: { "Turbo-Frame" => "notification_center" }

      post user_session_path, params: { user: { email: user.email, password: "Soilmate123!" } }

      expect(response).to redirect_to(root_path)
    end

    # A normal page the user opened while signed out is still remembered
    it "goes back to the page the user opened before logging in" do
      user = create(:user)
      get impact_path

      post user_session_path, params: { user: { email: user.email, password: "Soilmate123!" } }

      expect(response).to redirect_to(impact_path)
    end

    # The page should link to sign up and to forgot password
    it "shows the Welcome back page with links to sign up and reset password" do
      get new_user_session_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Welcome back", new_user_registration_path, new_user_password_path)
    end

    it "has a Sign up button in the navigation, like the landing page" do
      get new_user_session_path

      expect(response.body).to match(%r{<nav class="sm-auth__nav".*Sign up.*</nav>}m)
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
