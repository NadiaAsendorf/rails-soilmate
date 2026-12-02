# Only the owner of a space may see or change it. Anyone signed in may create their own.
class SpacePolicy < ApplicationPolicy
  def show?
    record.user == user
  end

  def create?
    record.user == user
  end

  # Only the owner may change their space (used by the onboarding space and photo steps)goit
  def update?
    record.user == user
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      scope.where(user: user)
    end
  end
end
