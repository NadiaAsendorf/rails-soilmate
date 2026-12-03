# Users may only see and change their own profile.
class UserPolicy < ApplicationPolicy
  def show?
    record == user
  end

  def update?
    record == user
  end
end
