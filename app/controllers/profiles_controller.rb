# The gardener's profile: everything Soilmate's AI uses to plan for them
# (see SoilmateContext). update is also used by quick toggles elsewhere.
class ProfilesController < ApplicationController
  def edit
    @user = current_user
    authorize @user
  end

  def update
    @user = current_user
    authorize @user

    if @user.update(profile_params)
      redirect_back_or_to edit_profile_path, notice: "Profile saved.", status: :see_other
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def profile_params
    params.require(:user).permit(:first_name, :care_style, :weekly_minutes, :food_preferences,
                                 :household_adults, :household_kids)
  end
end
