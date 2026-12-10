# The page for one crop in a plan ("my basil"), and changing its stage or health (one dropdown).
class PlantingsController < ApplicationController
  before_action :set_planting

  def show
    @overview = PlantingOverview.new(@planting).call
    @plant_died = flash[:plant_died] # the "oh no" popup, once, right after marking it as died
    # The growing guide as a learning path; the expert badge celebrates once, right after the last lesson
    @lessons = CropLessons.new(@planting.crop, @overview[:quantity])
    @lesson_badge = flash[:lesson_badge]
  end

  def update
    if @planting.update(planting_params)
      redirect_after_update
    else
      redirect_to @planting, alert: @planting.errors.full_messages.to_sentence, status: :see_other
    end
  end

  private

  # Has issues: to the chat about it. Died: back with the "oh no" popup. A stage: back to the page.
  def redirect_after_update
    if @planting.saved_change_to_health? && @planting.struggling?
      redirect_to help_chat, notice: "Tell Soilmate what you see: spots, holes, droopy or yellow leaves…",
                             status: :see_other
    elsif @planting.saved_change_to_health? && @planting.died?
      redirect_to @planting, flash: { plant_died: true }, status: :see_other
    else
      redirect_to @planting, notice: "Status updated.", status: :see_other
    end
  end

  def set_planting
    @planting = Planting.includes(:crop, plan: :space).find(params[:id])
    authorize @planting
  end

  # The chat about this plant (reopened if there is one), so Soilmate can help with its issues
  def help_chat
    Chat.find_or_start(user: current_user, planting: @planting).tap(&:save!)
  end

  def planting_params
    params.require(:planting).permit(:stage, :status)
  end
end
