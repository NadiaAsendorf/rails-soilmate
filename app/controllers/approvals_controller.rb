# The gardener approves a plan Soilmate proposed: it becomes a real Plan, or, in the chat of the
# running plan ("Change my plan"), it updates that plan (ProposalApproval).
class ApprovalsController < ApplicationController
  def create
    message = Message.find(params[:message_id])
    authorize message, :approve?
    return redirect_to(today_path, notice: "This plan was already approved.") if message.approved?
    # Older versions are folded away in the chat; only the newest one can be approved
    unless message == message.chat.latest_proposal_message
      return redirect_to(chat_path(message.chat), alert: "Please approve the newest version.")
    end

    approval = ProposalApproval.new(message)
    updating = approval.updating? # asked first: after saving, the chat's plan is always active
    approval.call
    redirect_after(updating, message.chat.space)
  end

  private

  def redirect_after(updating, space)
    if updating
      # My Space shows the changed crops
      redirect_to space_path(space), notice: "Plan updated. New crops have their first tasks on Today."
    else
      # Today shows the new plan's first tasks (buying the supplies, sowing)
      redirect_to today_path,
                  notice: "Your plan is ready! Your first tasks are below, the shopping list is on My Space."
    end
  end
end
