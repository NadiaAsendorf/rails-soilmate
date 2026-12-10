# Plans the next three weeks of care for a plan: tasks with step-by-step guides.
# Crops planted today first get StartTasks (buy supplies, sow or plant), then the care.
#
#   CareTaskPlanner.new(plan).call            # AI first, rules if the AI has no answer
#   CareTaskPlanner.new(plan, use_ai: false).call # rules only (seeds, tests)
#   CareTaskPlanner.new(plan, today: last_task_day + 1).call # the next three weeks (CareTaskTopUp)
#
# #call does both parts. A new plan (PlanBuilder) saves #start at once and runs #care in a
# background job (CareTaskPlanJob), because the AI can take longer than a page may load.
#
# The AI version (AiCareTasks) fits the gardener's time and care style; the
# rules (CareTaskRules) use the crop's own guidance. Both return the same kind
# of list, which is saved here.
class CareTaskPlanner
  # plantings: only these crops (e.g. the ones added by PlanUpdater); all the plan's crops when nil
  def initialize(plan, today: Date.today, use_ai: true, plantings: nil)
    @plan = plan
    @today = today
    @use_ai = use_ai
    @only_plantings = plantings
  end

  def call
    start
    care
  end

  # The first day: get the supplies, then sow or plant (StartTasks). No AI, so it's quick.
  # One supplies task per plan: while one is still to do, it moves to today instead of a second one
  # (its shopping list is read live, so it lists the new crops too).
  def start
    tasks = StartTasks.new(@plan, plantings, today: @today).call
    open_supplies = @plan.tasks.pending.find_by(planting_id: nil, title: Task::SUPPLIES_TITLE)
    if open_supplies
      open_supplies.update!(due_on: @today)
      tasks = tasks.reject { |task| task[:planting].nil? && task[:title] == Task::SUPPLIES_TITLE }
    end
    save_tasks(tasks)
  end

  # The weeks of care: the AI's (AiCareTasks), or the rules' when the AI has no answer
  def care
    return if plantings.empty?

    tasks = (AiCareTasks.new(@plan, plantings, today: @today).call if @use_ai)
    tasks ||= plantings.flat_map { |planting| CareTaskRules.new(planting, today: @today).call }
    save_tasks(tasks)
  end

  private

  def plantings
    @plantings ||= (@only_plantings || @plan.plantings.includes(:crop))
                   .reject { |planting| planting.done? || planting.died? }
  end

  def save_tasks(tasks)
    Task.transaction { tasks.each { |attributes| save_task(attributes) } }
  end

  def save_task(attributes)
    steps = attributes.fetch(:steps, [])
    task = @plan.tasks.create!(attributes.except(:steps))
    steps.each_with_index do |step, index|
      task.guide_steps.create!(step.merge(position: index + 1))
    end
  end
end
