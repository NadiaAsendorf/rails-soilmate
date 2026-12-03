# Everything the My Space screen shows about the user's spaces, one summary per space,
# plus the next tasks of all of them together.
#
#   MySpaceOverview.new([current_space, *other_spaces]).call
#   # => { spaces: [{ space:, plan:, overview:, planning_chat: }, ...],
#   #      upcoming_tasks: [...] }
#
# overview comes from SpaceOverview (crops, planted m², sun). planning_chat is the chat the
# plan was approved in, so "Edit plan" can reopen it (nil for a quick plan or no plan).
class MySpaceOverview
  UPCOMING_TASKS_SHOWN = 5

  def initialize(spaces, today: Date.today)
    @spaces = spaces
    @today = today
  end

  def call
    summaries = @spaces.map { |space| summary(space) }
    { spaces: summaries, upcoming_tasks: upcoming_tasks(summaries) }
  end

  private

  def summary(space)
    plan = space.plans.active.order(created_at: :desc).first
    {
      space: space,
      plan: plan,
      overview: SpaceOverview.new(space, plan, today: @today).call,
      planning_chat: planning_chat(plan)
    }
  end

  def planning_chat(plan)
    return nil if plan.nil?

    plan.chats.planning.order(:created_at).last
  end

  def upcoming_tasks(summaries)
    summaries.flat_map { |summary| summary[:overview][:upcoming_tasks] }
             .sort_by { |task| [task.due_on, task.id] }.first(UPCOMING_TASKS_SHOWN)
  end
end
