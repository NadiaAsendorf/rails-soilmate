# My Space screen (show) and adding a first space (new/create).
class SpacesController < ApplicationController
  def show
    @space = Space.find(params[:id])
    authorize @space
    @plan = @space.plans.active.order(created_at: :desc).first
    @overview = SpaceOverview.new(@space, @plan).call
  end

  def new
    @space = Space.new(user: current_user, kind: "balcony")
    authorize @space
  end

  def create
    @space = Space.new(space_params.merge(user: current_user))
    authorize @space

    if @space.save
      redirect_to new_space_plan_path(@space), notice: "Space saved. Let's grow something!"
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def space_params
    # latitude and longitude are filled in by the city drop list (components/city_field)
    params.require(:space).permit(:name, :kind, :city, :latitude, :longitude,
                                  :area_m2, :sun_hours_per_day, :orientation)
  end
end
