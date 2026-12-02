# Plans the next three weeks of care for a plan: tasks with step-by-step guides.
#
#   CareTaskPlanner.new(plan).call            # AI first, rules if the AI has no answer
#   CareTaskPlanner.new(plan, use_ai: false).call # rules only (seeds, tests)
#
# The AI version (AiCareTasks) fits the gardener's time and care style; the
# rules (CareTaskRules) use the crop's own guidance. Both return the same kind
# of list, which is saved here.
class CareTaskPlanner
  def initialize(plan, today: Date.today, use_ai: true)
    @plan = plan
    @today = today
    @use_ai = use_ai
  end

  def call
    plantings = @plan.plantings.includes(:crop).reject(&:done?)
    return if plantings.empty?

    tasks = (AiCareTasks.new(@plan, plantings, today: @today).call if @use_ai)
    tasks ||= plantings.flat_map { |planting| CareTaskRules.new(planting, today: @today).call }
    Task.transaction { tasks.each { |attributes| save_task(attributes) } }
  end

  private

  def save_task(attributes)
    steps = attributes.fetch(:steps, [])
    task = @plan.tasks.create!(attributes.except(:steps))
    steps.each_with_index do |step, index|
      task.guide_steps.create!(step.merge(position: index + 1))
    end
  end
end
