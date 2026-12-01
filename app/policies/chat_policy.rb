# You can only see and start your own chats.
class ChatPolicy < ApplicationPolicy
  def index?
    true
  end

  def show?
    owner?
  end

  # A chat about a planting, or planning a space, must be about your own
  def create?
    owner? && own_planting? && own_space?
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      scope.where(user: user)
    end
  end

  private

  def owner?
    record.user == user
  end

  def own_planting?
    record.planting.nil? || record.planting.plan.space.user == user
  end

  def own_space?
    record.space.nil? || record.space.user == user
  end
end
