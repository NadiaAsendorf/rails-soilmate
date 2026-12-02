class HarvestsController < ApplicationController
  before_action :set_plantings

  def new
    # planting_id is set when coming from a crop card ("Log a harvest")
    @harvest = Harvest.new(planting_id: params[:planting_id], harvested_on: Date.today)
    authorize @harvest
  end

  def create
    @harvest = Harvest.new(harvest_params)
    authorize @harvest

    if @harvest.save
      crop_name = @harvest.planting.crop.name.downcase
      redirect_to space_path(@harvest.planting.plan.space), notice: "Logged #{@harvest.weight_g} g of #{crop_name}."
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  # The crops the user can choose from: plantings in their active plans
  def set_plantings
    @plantings = Planting.where(plan: policy_scope(Plan).active).includes(:crop, :plan)
  end

  def harvest_params
    params.require(:harvest).permit(:planting_id, :weight_g, :harvested_on, :note)
  end
end
