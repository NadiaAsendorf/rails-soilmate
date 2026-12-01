class ChatsController < ApplicationController
  def index
    @chats = policy_scope(Chat).includes(:plan, planting: :crop).order(updated_at: :desc)
  end

  def show
    @chat = Chat.find(params[:id])
    authorize @chat
    @messages = @chat.messages
  end

  # A general chat (✨ button), or a chat about one planting ("Ask Soilmate" on a crop).
  # There is one chat per planting, so asking again reopens it.
  def create
    planting = Planting.find_by(id: params[:planting_id])
    @chat = planting ? current_user.chats.find_or_initialize_by(planting: planting) : current_user.chats.build
    @chat.title ||= Chat.title_for(planting)
    authorize @chat

    @chat.save!
    redirect_to @chat
  end
end
