class MessagesController < ApplicationController
  def create
    @chat = Chat.find(params[:chat_id])
    authorize Message.new(chat: @chat)

    content = message_params[:content].to_s.strip
    return redirect_to(@chat, alert: "Type a question first.") if content.blank?

    @question, @answer = answer(content)

    respond_to do |format|
      format.turbo_stream # adds both messages to the page (create.turbo_stream.erb)
      format.html { redirect_to @chat }
    end
  end

  private

  # In a planning chat Soilmate answers with a new plan proposal; the previous
  # one is then folded away on the page (see create.turbo_stream.erb)
  def answer(content)
    @previous_proposal = @chat.latest_proposal_message if @chat.planning?
    responder = @chat.planning? ? PlanProposer.new(@chat) : ChatReply.new(@chat)
    responder.call(content)
  end

  def message_params
    params.require(:message).permit(:content)
  end
end
