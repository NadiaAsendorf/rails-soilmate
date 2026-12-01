# The impact page has no record of its own ("headless" policy):
#   authorize :impact, :show?
# The numbers on it are limited to the user's plans with policy_scope(Plan).
class ImpactPolicy < ApplicationPolicy
  def show?
    user.present?
  end
end
