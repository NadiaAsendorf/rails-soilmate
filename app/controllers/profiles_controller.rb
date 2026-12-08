# The Profile page: everything about the user in one place.
# - show: read-only (about you, weekly dedication, email, spaces, account) with a pencil to edit
# - edit: the forms for about you + weekly dedication (saved here, no password needed) and
#   Security (email/password, saved by Devise, see Users::RegistrationsController)
class ProfilesController < ApplicationController
  before_action :set_profile_page

  # GET /profile: read-only
  def show
    authorize @user
    @trip_prep = TripPrep.new(@user).call # nil without a trip
  end

  # GET /profile/edit: the forms
  def edit
    authorize @user
  end

  # PATCH /profile: saves the name and preferences, then shows the read-only profile
  def update
    authorize @user

    if @user.update(profile_params)
      redirect_to profile_path, notice: "Profile saved.", status: :see_other
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  # The user and every crop by group (food chips). Spaces have their own page (spaces#index).
  def set_profile_page
    @user = current_user
    @crop_groups = Crop.source_catalog.by_group
  end

  # The only user fields this form may change (email and password live in Security, handled by Devise)
  def profile_params
    params.require(:user).permit(:first_name, :care_style, :weekly_minutes, :other_food,
                                 :household_adults, :household_kids, liked_crops: [])
  end
end
