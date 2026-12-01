# Users may only change their own profile.
class UserPolicy < ApplicationPolicy
  def update?
    record == user
  end
end
