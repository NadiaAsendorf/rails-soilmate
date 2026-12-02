# A planting belongs to a plan; only the owner of the plan's space may see or change it.
class PlantingPolicy < ApplicationPolicy
  def show?
    owner?
  end

  def update?
    owner?
  end

  private

  def owner?
    record.plan.space.user == user
  end
end
