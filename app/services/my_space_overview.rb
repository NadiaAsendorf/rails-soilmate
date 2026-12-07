# Everything the My Space screen shows about the user's spaces, one summary per space.
# (What's coming up for all of them is TaskCalendar.)
#
#   MySpaceOverview.new([current_space, *other_spaces]).call
#   # => { spaces: [{ space:, plan:, overview:, planning_chat:, shopping_list:, layout: }, ...] }
#
# overview comes from SpaceOverview (crops, planted m², sun). planning_chat is the chat the
# plan was approved in, so "Edit plan" can reopen it (nil for a quick plan or no plan).
# shopping_list is what to buy for the plan (ShoppingList), nil without a plan.
# layout is the simplified picture of the space (GardenLayout), nil without crops.
class MySpaceOverview
  def initialize(spaces, today: Date.today)
    @spaces = spaces
    @today = today
  end

  def call
    { spaces: @spaces.map { |space| summary(space) } }
  end

  private

  def summary(space)
    plan = space.plans.active.order(created_at: :desc).first
    {
      space: space,
      plan: plan,
      overview: SpaceOverview.new(space, plan, today: @today).call,
      planning_chat: planning_chat(plan),
      shopping_list: (ShoppingList.for_plan(plan).call if plan),
      layout: GardenLayout.new(space, plan ? plan.plantings.includes(:crop).to_a : []).call
    }
  end

  def planning_chat(plan)
    return nil if plan.nil?

    plan.chats.planning.order(:created_at).last
  end
end
