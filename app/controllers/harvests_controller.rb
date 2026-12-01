# Log a harvest on one of the user's plantings.
class HarvestsController < ApplicationController
  before_action :set_plantings

  def new
    @harvest = Harvest.new(harvested_on: Date.today, planting_id: params[:planting_id])
    authorize @harvest
  end

  def create
    @harvest = Harvest.new(harvest_params)
    # Only allow the user's own plantings
    @harvest.planting = @plantings.find_by(id: harvest_params[:planting_id])
    authorize @harvest

    if @harvest.save
      redirect_to impact_path, notice: "Harvest logged. Nice work!"
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def set_plantings
    @plantings = Planting.joins(plan: :space).where(spaces: { user_id: current_user.id })
                         .includes(:crop).order(:planted_on)
  end

  def harvest_params
    params.require(:harvest).permit(:planting_id, :harvested_on, :weight_g, :note)
  end
end
