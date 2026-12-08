# Only the owner of a space may see or change it. Anyone signed in may create their own.
class SpacePolicy < ApplicationPolicy
  # My spaces: the list itself is limited to your own spaces by the Scope below
  def index?
    true
  end

  def show?
    record.user == user
  end

  def create?
    record.user == user
  end

  # Only the owner may change their space (edit page, onboarding space and photo steps)
  def update?
    record.user == user
  end

  # Only the owner may delete their space (the bin on My spaces)
  def destroy?
    record.user == user
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      scope.where(user: user)
    end
  end
end
