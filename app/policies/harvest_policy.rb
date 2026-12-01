# A harvest can only be logged on one of your own plantings.
class HarvestPolicy < ApplicationPolicy
  def create?
    record.planting.nil? || record.planting.plan.space.user == user
  end
end
