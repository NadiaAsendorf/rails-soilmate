# Starts planning a space together with Soilmate: creates a planning chat and
# asks Soilmate for a first proposal, which the gardener can refine or approve.
class PlanningChatsController < ApplicationController
  def create
    space = Space.find(params[:space_id])
    @chat = current_user.chats.build(kind: "planning", space: space, title: "Plan for #{space.name}")
    authorize @chat

    @chat.save!
    PlanProposer.new(@chat).call
    redirect_to @chat
  end
end
