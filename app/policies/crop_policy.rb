# Crops are shared reference data. Only admins review the crops the AI added
# (approve or reject them, from the review dialog that opens when they log in).
class CropPolicy < ApplicationPolicy
  def review?
    user.admin?
  end
end
