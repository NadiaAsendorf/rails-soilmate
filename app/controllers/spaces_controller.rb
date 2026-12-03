# My Space screen (show), adding a space (new/create) and changing it (edit/update).
class SpacesController < ApplicationController
  def show
    @space = Space.find(params[:id])
    authorize @space
    session[:space_id] = @space.id # Today and the tab bar now follow this space
    @other_spaces = policy_scope(Space).where.not(id: @space.id).order(:name)
    @plan = @space.plans.active.order(created_at: :desc).first
    @overview = SpaceOverview.new(@space, @plan).call
    @other_crop_groups = SpaceCropGroups.new(@other_spaces).call # their plants, shown below
  end

  def new
    @space = Space.new(user: current_user, kind: "balcony")
    authorize @space
  end

  def create
    @space = Space.new(space_params.merge(user: current_user))
    authorize @space

    if @space.save
      session[:space_id] = @space.id
      redirect_to new_space_plan_path(@space), notice: "Space saved. Let's grow something!"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @space = Space.find(params[:id])
    authorize @space
  end

  # Changing the city looks up its new location (see Space#locate_city)
  def update
    @space = Space.find(params[:id])
    authorize @space

    if @space.update(space_params)
      redirect_to @space, notice: "Space updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def space_params
    # latitude and longitude are filled in by the city drop list (components/city_field)
    params.require(:space).permit(:name, :kind, :city, :latitude, :longitude, :area_m2, :sun_hours_per_day,
                                  :orientation, :growing_method, :soil_depth, :covered, :wind, :water_access,
                                  :photo)
  end
end
