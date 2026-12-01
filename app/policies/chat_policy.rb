# You can only see and start your own chats.
class ChatPolicy < ApplicationPolicy
  def index?
    true
  end

  def show?
    owner?
  end

  # A chat about a planting must be about one of your own plantings
  def create?
    owner? && (record.planting.nil? || record.planting.plan.space.user == user)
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
end
