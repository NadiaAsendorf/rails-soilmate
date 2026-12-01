# Only the owner of a plan's space may see or change the plan.
class PlanPolicy < ApplicationPolicy
  # The list itself is filtered by Scope below
  def index?
    true
  end

  def show?
    owner?
  end

  def create?
    owner?
  end

  def update?
    owner?
  end

  def destroy?
    owner?
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      scope.joins(:space).where(spaces: { user_id: user.id })
    end
  end

  private

  def owner?
    record.space.user == user
  end
end
