class PlansController < ApplicationController
  before_action :set_space, only: %i[new create]
  before_action :set_plan, only: %i[show edit update destroy]

  def index
    @plans = policy_scope(Plan).includes(:space).order(created_at: :desc)
  end

  # The active plan lives on My Space; archived plans keep their own page (history)
  def show
    return redirect_to(space_path(@plan.space)) if @plan.active?

    @plantings = @plan.plantings.includes(:crop)
    @upcoming_tasks = @plan.tasks.pending.where(due_on: Date.today..).order(:due_on).limit(10)
  end

  # "New plan" button: with one space go straight to it, otherwise choose a space
  def pick_space
    authorize Plan, :pick_space?
    @spaces = current_user.spaces.order(:name)

    redirect_to new_space_plan_path(@spaces.first) if @spaces.one?
  end

  def new
    @plan = Plan.new(space: @space)
    authorize @plan
  end

  def create
    authorize Plan.new(space: @space)
    @plan = PlanGenerator.new(@space).call

    if @plan.persisted?
      redirect_to @plan, notice: "Your growing plan is ready!"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @plan.update(plan_params)
      redirect_to @plan, notice: "Plan updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @plan.destroy
    redirect_to plans_path, notice: "Plan deleted.", status: :see_other
  end

  private

  def set_space
    @space = Space.find(params[:space_id])
    @active_plan = @space.plans.active.first # a new plan will archive it
  end

  def set_plan
    @plan = Plan.find(params[:id])
    authorize @plan
  end

  def plan_params
    params.require(:plan).permit(:title, :summary, :status)
  end
end
