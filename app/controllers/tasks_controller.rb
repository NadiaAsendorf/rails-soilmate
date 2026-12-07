# show: the step-by-step guide for a task. update: tick it done / pending / skipped.
class TasksController < ApplicationController
  before_action :set_task

  def show
    @guide_steps = @task.guide_steps
  end

  def update
    # Ticked in Today's Missed card: keep that card open after the page reloads
    flash[:open] = "missed" if params[:open] == "missed"
    if @task.update(task_params)
      redirect_back_or_to today_path, status: :see_other
    else
      redirect_back_or_to today_path, alert: @task.errors.full_messages.to_sentence, status: :see_other
    end
  end

  private

  def set_task
    @task = Task.find(params[:id])
    authorize @task
  end

  def task_params
    params.require(:task).permit(:status)
  end
end
