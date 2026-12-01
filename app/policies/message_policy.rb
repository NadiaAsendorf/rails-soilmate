# You can only send messages in your own chats,
# and only approve plans Soilmate proposed in your own chats.
class MessagePolicy < ApplicationPolicy
  def create?
    record.chat.user == user
  end

  def approve?
    create? && record.proposal?
  end
end
