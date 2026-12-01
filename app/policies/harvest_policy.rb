# You can only log harvests for plantings in your own spaces.
class HarvestPolicy < ApplicationPolicy
  def create?
    # No planting chosen yet: let the form show the "must exist" validation error
    return true if record.planting.nil?

    record.planting.plan.space.user == user
  end
end
