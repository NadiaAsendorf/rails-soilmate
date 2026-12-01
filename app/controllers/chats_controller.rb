class ChatsController < ApplicationController
  def index
    @chats = policy_scope(Chat).includes(:plan, planting: :crop).order(updated_at: :desc)
  end

  def show
    @chat = Chat.find(params[:id])
    authorize @chat
    @messages = @chat.messages
  end

  # A general chat (floating ✨ button), or a chat about one planting ("Ask Soilmate about…")
  def create
    planting = Planting.find_by(id: params[:planting_id])
    @chat = Chat.find_or_start(user: current_user, planting: planting)
    authorize @chat

    @chat.save!
    redirect_to @chat
  end
end
