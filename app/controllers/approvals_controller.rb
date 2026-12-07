# The gardener approves a plan Soilmate proposed: it becomes a real Plan.
class ApprovalsController < ApplicationController
  def create
    message = Message.find(params[:message_id])
    authorize message, :approve?

    chat = message.chat
    return redirect_to(today_path, notice: "This plan was already approved.") if chat.plan

    ProposalApproval.new(message).call
    # Today shows the new plan's first tasks (buying the supplies, sowing)
    redirect_to today_path, notice: "Your plan is ready! Your first tasks are below, the shopping list is on My Space."
  end
end
