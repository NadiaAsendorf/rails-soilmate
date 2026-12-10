# The onboarding modal shown after sign up: 5 short steps that fill in the profile and the first space.
# Every step is optional: the user can skip one step or all of them.
class OnboardingController < ApplicationController
  # The steps, in order. Each one has a partial in app/views/onboarding/ (e.g. _food.html.erb)
  STEPS = %w[food time household space photo].freeze

  # Steps that save the user's space instead of the user
  SPACE_STEPS = %w[space photo].freeze

  before_action :set_step
  before_action :set_record

  # GET /onboarding/:step: shows one step of the modal
  def show
    authorize @record, @record.new_record? ? :create? : :update?

    # The photo belongs to a space, so without a space there is nothing to show
    redirect_to finish_path if @step == "photo" && current_space.nil?
  end

  # PATCH /onboarding/:step: saves what the user chose and moves to the next step
  def update
    authorize @record, @record.new_record? ? :create? : :update?

    if @record.update(step_params)
      redirect_to next_path, status: :see_other
    else
      render :show, status: :unprocessable_content
    end
  end

  private

  # Loads the current step and works out its number and the Back / Skip / "do this later" links
  def set_step
    @step = params[:step]
    @step_number = STEPS.index(@step) + 1
    @total_steps = STEPS.size
    # The progress bar grows from the previous step to this one (20% -> 40%)
    @progress = @step_number * 100 / @total_steps
    @previous_progress = (@step_number - 1) * 100 / @total_steps
    @previous_path = onboarding_path(STEPS[@step_number - 2]) if @step_number > 1
    @next_path = next_path
    @finish_path = finish_path # used by "I'll do this later" (skip all steps)
  end

  # What this step's form saves: the user's space (new if they have none yet) or the user
  def set_record
    @record = if SPACE_STEPS.include?(@step)
                current_space || Space.new(user: current_user, kind: "balcony")
              else
                current_user
              end
  end

  # The next step, or the end of the onboarding after the last step.
  # The photo step is skipped when the user has no space to attach it to.
  def next_path
    next_step = STEPS[@step_number]
    return finish_path if next_step.nil?
    return finish_path if next_step == "photo" && current_space.nil?

    onboarding_path(next_step)
  end

  # After the onboarding: Today if the user has a space, otherwise the page to add one
  def finish_path
    current_space ? today_path : new_space_path
  end

  # The fields each step may change. Nothing chosen is fine (fetch with a default).
  def step_params
    case @step
    when "space"
      params.fetch(:space, {}).permit(:name, :kind, :city, :latitude, :longitude, :country_code, :country_name,
                                      :area_m2, :sun_hours_per_day, :orientation, growing_methods: [])
    when "photo"
      params.fetch(:space, {}).permit(:photo)
    else
      params.fetch(:user, {}).permit(:weekly_minutes, :care_style, :household_adults, :household_kids, food_tags: [])
    end
  end
end
