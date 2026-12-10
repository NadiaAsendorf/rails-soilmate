# Starts planning a space together with Soilmate: creates a planning chat and
# asks Soilmate for a first proposal, which the gardener can refine or approve.
# Every "Make a plan" button posts here, so an unfinished planning chat for the
# space (no plan approved yet) is reopened instead of starting another one.
# With plan_id ("Change my plan" for a plan made without a chat) it opens that plan's own chat.
class PlanningChatsController < ApplicationController
  def create
    space = Space.find(params[:space_id])
    plan = space.plans.active.find_by(id: params[:plan_id]) if params[:plan_id]
    @chat = plan ? change_chat(space, plan) : (open_chat(space) || new_chat(space))
    authorize @chat
    return redirect_to(@chat) if @chat.persisted?

    @chat.save!
    plan ? @chat.greet_plan_change! : PlanProposer.new(@chat).call
    redirect_to @chat
  end

  private

  def new_chat(space)
    current_user.chats.build(kind: "planning", space: space, title: "Plan for #{space.name}")
  end

  def open_chat(space)
    current_user.chats.planning.where(space: space, plan: nil).order(:created_at).last
  end

  # "Change my plan" for a plan made without a chat (a quick plan): its own chat, reopened next time
  def change_chat(space, plan)
    current_user.chats.planning.where(space: space, plan: plan).order(:created_at).last ||
      current_user.chats.build(kind: "planning", space: space, plan: plan, title: "Change #{plan.title}")
  end
end
