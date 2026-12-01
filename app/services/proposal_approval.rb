# Turns the plan Soilmate proposed in a planning chat into a real Plan,
# exactly as the gardener saw it, and links the chat to it.
#
#   plan = ProposalApproval.new(message).call
class ProposalApproval
  def initialize(message)
    @message = message
    @chat = message.chat
    @proposal = message.proposal
  end

  def call
    plan = PlanBuilder.new(@chat.space).call(
      title: @proposal["title"], summary: @proposal["summary"], plantings: plantings
    )
    @chat.update!(plan: plan)
    plan
  end

  private

  # [{ crop: tomato, area_m2: 4.0 }, ...]; crops deleted since the proposal are skipped
  def plantings
    @proposal["crops"].filter_map do |item|
      crop = Crop.find_by(id: item["crop_id"])
      { crop: crop, area_m2: item["area_m2"].to_f } if crop
    end
  end
end
