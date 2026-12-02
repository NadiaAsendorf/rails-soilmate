# The Profile page: everything about the user in one place.
# - About you + weekly dedication (saved here, no password needed). Also used by the
#   care-style toggle on My Space.
# - Security, Spaces and Account sections (email/password and delete are saved by Devise,
#   see Users::RegistrationsController).
class ProfilesController < ApplicationController
  before_action :set_profile_page

  # GET /profile/edit: shows the Profile page
  def edit
    authorize @user
  end

  # PATCH /profile: saves the name and preferences, then goes back to the page the user came from
  def update
    authorize @user

    if @user.update(profile_params)
      redirect_back_or_to edit_profile_path, notice: "Profile saved.", status: :see_other
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  # The user and their spaces (for the Spaces section)
  def set_profile_page
    @user = current_user
    @spaces = current_user.spaces.order(:created_at)
  end

  # The only user fields this form may change (email and password live in Security, handled by Devise)
  def profile_params
    params.require(:user).permit(:first_name, :care_style, :weekly_minutes, :food_preferences,
                                 :household_adults, :household_kids)
  end
end
