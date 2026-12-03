# Devise's sign up / account controller, with a few changes:
# - new users go to the onboarding after signing up
# - the account settings (email, password, delete) live on the Profile page
module Users
  class RegistrationsController < Devise::RegistrationsController
    # The Profile page needs the user and their spaces when Devise shows it again after an error
    before_action :set_profile_page, only: :update

    # GET /users/edit: there is no separate account page, everything is on the Profile page
    def edit
      redirect_to profile_path
    end

    protected

    # Devise calls this right after a successful sign up.
    # We open the onboarding (step 1) so the user can fill in their profile.
    def after_sign_up_path_for(_resource)
      onboarding_path("food")
    end

    # Devise calls this after the email or password was changed: back to the Profile page
    def after_update_path_for(_resource)
      profile_path
    end

    private

    # Same data as ProfilesController#edit, for the Profile page shown after a failed update
    def set_profile_page
      @user = current_user
      @spaces = current_user.spaces.order(:created_at)
      @crop_groups = Crop.by_group
    end
  end
end
