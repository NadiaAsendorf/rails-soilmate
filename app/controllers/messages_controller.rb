class MessagesController < ApplicationController
  def create
    @chat = Chat.find(params[:chat_id])
    authorize Message.new(chat: @chat)

    content = params.dig(:message, :content).to_s.strip
    crop_ids = Array(params[:crop_ids]).compact_blank # ticked in the crop picker (planning chats)
    return redirect_to(@chat, alert: "Type a question first.") if content.blank? && crop_ids.empty?

    @question, @answer = answer(content, crop_ids)

    respond_to do |format|
      format.turbo_stream # adds both messages to the page (create.turbo_stream.erb)
      format.html { redirect_to @chat }
    end
  end

  private

  # In a planning chat Soilmate answers with a new plan proposal; the previous
  # one is then folded away on the page (see create.turbo_stream.erb)
  def answer(content, crop_ids)
    return ChatReply.new(@chat).call(content) unless @chat.planning?

    @previous_proposal = @chat.latest_proposal_message
    PlanProposer.new(@chat).call(content, crop_ids: crop_ids)
  end
end
