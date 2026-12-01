class MessagesController < ApplicationController
  def create
    @chat = Chat.find(params[:chat_id])
    authorize Message.new(chat: @chat)

    content = message_params[:content].to_s.strip
    return redirect_to(@chat, alert: "Type a question first.") if content.blank?

    @question, @answer = ChatReply.new(@chat).call(content)

    respond_to do |format|
      format.turbo_stream # adds both messages to the page (create.turbo_stream.erb)
      format.html { redirect_to @chat }
    end
  end

  private

  def message_params
    params.require(:message).permit(:content)
  end
end
