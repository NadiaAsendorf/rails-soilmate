# You can only send messages in your own chats.
class MessagePolicy < ApplicationPolicy
  def create?
    record.chat.user == user
  end
end
