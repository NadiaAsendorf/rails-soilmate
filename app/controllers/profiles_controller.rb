# Personal AI context. For now only update, used by the care-style toggle on My Space.
class ProfilesController < ApplicationController
  def update
    authorize current_user

    if current_user.update(profile_params)
      redirect_back_or_to today_path, status: :see_other
    else
      redirect_back_or_to today_path, alert: current_user.errors.full_messages.to_sentence, status: :see_other
    end
  end

  private

  def profile_params
    params.require(:user).permit(:care_style, :weekly_minutes, :food_preferences, :household_adults, :household_kids)
  end
end
