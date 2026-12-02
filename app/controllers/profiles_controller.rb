# Personal AI context. Used by the care-style toggle on My Space and by the
# Profile section of the Account page. No password needed for these fields.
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

  # The only user fields this form may change (email and password live in Security, handled by Devise)
  def profile_params
    params.require(:user).permit(:first_name, :care_style, :weekly_minutes, :food_preferences,
                                 :household_adults, :household_kids)
  end
end
