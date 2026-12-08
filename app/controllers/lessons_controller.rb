# "Got it" on a lesson of a crop's growing guide (the learning path on the crop page, CropLessons).
# Back to the same page, which reloads with Turbo's morph and keeps the scroll position (the
# planting page sets turbo_refreshes_with), so nothing jumps. After the last lesson the expert
# badge appears with a little celebration (once: flash[:lesson_badge]).
class LessonsController < ApplicationController
  # PATCH /plantings/:planting_id/lessons/:key
  def update
    planting = Planting.find(params[:planting_id])
    authorize planting, :update?

    if Planting::LESSONS.include?(params[:key])
      planting.learn!(params[:key])
      flash[:lesson_badge] = true if all_learned?(planting)
    end
    redirect_to planting, status: :see_other
  end

  private

  def all_learned?(planting)
    CropLessons.new(planting.crop, PlantingQuantity.new(planting).call).complete?(planting.learned_lessons)
  end
end
