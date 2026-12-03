# The gardener approves a plan Soilmate proposed: it becomes a real Plan.
class ApprovalsController < ApplicationController
  def create
    message = Message.find(params[:message_id])
    authorize message, :approve?

    chat = message.chat
    return redirect_to(chat.plan, notice: "This plan was already approved.") if chat.plan

    plan = ProposalApproval.new(message).call
    redirect_to plan, notice: "Your plan is ready! Your shopping list is on My Space."
  end
end
