# Turns the plan Soilmate proposed in a planning chat into a real Plan,
# exactly as the gardener saw it, and links the chat to it.
# "Change my plan" reopens the chat of the running plan: a newer proposal there updates that
# same plan (PlanUpdater), so the crops already growing keep their stage and harvests.
#
#   plan = ProposalApproval.new(message).call
class ProposalApproval
  def initialize(message)
    @message = message
    @chat = message.chat
    @proposal = message.proposal
  end

  def call
    attributes = { title: @proposal["title"], summary: @proposal["summary"], plantings: plantings }
    plan = if updating?
             PlanUpdater.new(@chat.plan).call(**attributes)
           else
             PlanBuilder.new(@chat.space).call(**attributes)
           end
    @chat.update!(plan: plan)
    @message.update!(approved_at: Time.current)
    plan
  end

  # True when approving changes the chat's running plan instead of making a new one
  def updating?
    @chat.plan&.active? || false
  end

  private

  # [{ crop: tomato, area_m2: 4.0 }, ...]; crops deleted since the proposal are skipped.
  # Older proposals for a space without a size have 0 m² crops: then the space is shared evenly.
  def plantings
    chosen = @proposal["crops"].filter_map do |item|
      crop = Crop.find_by(id: item["crop_id"])
      { crop: crop, area_m2: item["area_m2"].to_f } if crop
    end
    return chosen if chosen.all? { |planting| planting[:area_m2].positive? }

    PlanBuilder.even_split(@chat.space, chosen.map { |planting| planting[:crop] })
  end
end
