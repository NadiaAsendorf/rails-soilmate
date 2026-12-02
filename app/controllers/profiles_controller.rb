# Personal AI context. Used by the care-style toggle on My Space and by the
# Profile section of the Account page. No password needed for these fields.
class ProfilesController < ApplicationController
  # PATCH /profile: saves the user's name and preferences, then goes back to the page they came from
  def update
    authorize current_user

    if current_user.update(profile_params)
      redirect_back_or_to today_path, status: :see_other
    else
      redirect_back_or_to today_path, alert: current_user.errors.full_messages.to_sentence, status: :see_other
    end
  end

  private

  # The only user fields this form may change (email and password live in Security, handled by Devise)
  def profile_params
    params.require(:user).permit(:first_name, :care_style, :weekly_minutes, :food_preferences,
                                 :household_adults, :household_kids)
  end
end
