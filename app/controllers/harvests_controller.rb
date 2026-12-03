# Log a harvest (new/create), or fix or remove one from Impact's recent harvests (edit/update/destroy).
class HarvestsController < ApplicationController
  before_action :set_plantings
  before_action :set_harvest, only: %i[edit update destroy]

  def new
    # planting_id is set when coming from a crop card ("Log a harvest")
    @harvest = Harvest.new(planting_id: params[:planting_id], harvested_on: Date.today)
    authorize @harvest
  end

  def create
    @harvest = Harvest.new(harvest_params)
    authorize @harvest

    if @harvest.save
      # My Space then shows the thank-you (HarvestCelebration) once, instead of a plain notice
      flash[:celebrate_harvest] = @harvest.id
      redirect_to space_path(@harvest.planting.plan.space)
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize @harvest
    @plantings = @plantings.to_a | [@harvest.planting] # its crop may be in an archived plan
  end

  def update
    authorize @harvest

    if @harvest.update(harvest_params)
      redirect_to impact_path, notice: "Harvest updated."
    else
      @plantings = @plantings.to_a | [@harvest.planting]
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize @harvest
    @harvest.destroy
    redirect_to impact_path, notice: "Harvest deleted.", status: :see_other
  end

  private

  def set_harvest
    @harvest = Harvest.find(params[:id])
  end

  # The crops the user can choose from: plantings in their active plans
  def set_plantings
    @plantings = Planting.where(plan: policy_scope(Plan).active).includes(:crop, plan: :space)
  end

  def harvest_params
    params.require(:harvest).permit(:planting_id, :weight_g, :harvested_on, :note)
  end
end
