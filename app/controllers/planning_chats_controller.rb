# Starts planning a space together with Soilmate: creates a planning chat and
# asks Soilmate for a first proposal, which the gardener can refine or approve.
# Every "Make a plan" button posts here, so an unfinished planning chat for the
# space (no plan approved yet) is reopened instead of starting another one.
class PlanningChatsController < ApplicationController
  def create
    space = Space.find(params[:space_id])
    @chat = open_chat(space) || new_chat(space)
    authorize @chat
    return redirect_to(@chat) if @chat.persisted?

    @chat.save!
    PlanProposer.new(@chat).call
    redirect_to @chat
  end

  private

  def new_chat(space)
    current_user.chats.build(kind: "planning", space: space, title: "Plan for #{space.name}")
  end

  def open_chat(space)
    current_user.chats.planning.where(space: space, plan: nil).order(:created_at).last
  end
end
