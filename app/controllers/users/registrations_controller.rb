# Devise's sign up / account controller, with one change: where new users go after signing up.
module Users
  class RegistrationsController < Devise::RegistrationsController
    protected

    # Devise calls this right after a successful sign up.
    # We open the onboarding (step 1) so the user can fill in their profile.
    def after_sign_up_path_for(_resource)
      onboarding_path("food")
    end
  end
end
