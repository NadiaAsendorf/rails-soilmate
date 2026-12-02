# The page for one crop in a plan ("my basil"), and changing its growth stage.
class PlantingsController < ApplicationController
  before_action :set_planting

  def show
    @overview = PlantingOverview.new(@planting).call
  end

  def update
    if @planting.update(planting_params)
      redirect_to @planting, notice: "Stage updated.", status: :see_other
    else
      redirect_to @planting, alert: @planting.errors.full_messages.to_sentence, status: :see_other
    end
  end

  private

  def set_planting
    @planting = Planting.includes(:crop, plan: :space).find(params[:id])
    authorize @planting
  end

  def planting_params
    params.require(:planting).permit(:stage)
  end
end
