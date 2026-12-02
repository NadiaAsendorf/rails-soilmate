# My Space screen (show), adding a space (new/create) and changing it (edit/update).
class SpacesController < ApplicationController
  def show
    @space = Space.find(params[:id])
    authorize @space
    session[:space_id] = @space.id # Today and the tab bar now follow this space
    @other_spaces = policy_scope(Space).where.not(id: @space.id).order(:name)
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
    params.require(:space).permit(:name, :kind, :city, :area_m2, :sun_hours_per_day, :orientation)
  end
end
