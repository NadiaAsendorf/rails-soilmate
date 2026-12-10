# My spaces list (index, from the avatar menu), My Space screen (show), adding a space (new/create)
# changing it (edit/update) and deleting it (destroy, from My spaces).
class SpacesController < ApplicationController
  def index
    @spaces = policy_scope(Space).includes(:plans).order(:created_at)
  end

  def show
    @space = Space.find(params[:id])
    authorize @space
    session[:space_id] = @space.id # Today and the tab bar now follow this space
    # Every space on one page, the one opened first
    other_spaces = policy_scope(Space).where.not(id: @space.id).order(:created_at)
    @my_spaces = MySpaceOverview.new([@space, *other_spaces]).call
    @celebration = harvest_celebration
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

  # Deletes the space with its plans, tasks and harvests (see the has_many ... dependent: :destroy chain)
  def destroy
    @space = Space.find(params[:id])
    authorize @space
    @space.destroy
    # Today and the tab bar then follow the user's first other space (ApplicationController#current_space)
    session.delete(:space_id) if session[:space_id] == @space.id
    redirect_to spaces_path, notice: "#{@space.name} deleted.", status: :see_other
  end

  private

  # Right after logging a harvest (HarvestsController#create): the thank-you, shown once
  def harvest_celebration
    harvest = Harvest.for_plans(current_user.plans).find_by(id: flash[:celebrate_harvest])
    harvest && HarvestCelebration.new(harvest).call
  end

  def space_params
    # latitude, longitude and the country are filled in by the city drop list (components/city_field)
    # length_m and width_m come from the live garden's "Edit garden" form (they set area_m2, see Space)
    params.require(:space).permit(:name, :kind, :city, :latitude, :longitude, :country_code, :country_name,
                                  :area_m2, :length_m, :width_m, :sun_hours_per_day, :orientation, :soil_depth,
                                  :covered, :wind, :water_access, growing_methods: [])
  end
end
