# An admin approves or rejects a crop the AI added (Crop status "pending"), from the review
# dialog that opens when they log in (components/crop_review). Approved crops are offered to
# everyone in their regions; rejected ones are never offered again.
class CropReviewsController < ApplicationController
  DECISIONS = %w[approved rejected].freeze

  # PATCH /crop_reviews/:id, decision: "approved" or "rejected"
  def update
    crop = Crop.pending.find(params[:id])
    authorize crop, :review?

    if DECISIONS.include?(params[:decision])
      crop.update!(status: params[:decision])
      flash[:notice] = "#{crop.name} #{params[:decision]}."
    end
    redirect_back fallback_location: root_path
  end

  # POST /crop_reviews/later: hides the dialog until the next log in (logging out clears the session)
  def later
    authorize Crop, :review?
    session[:crop_review_later] = true
    redirect_back fallback_location: root_path
  end
end
