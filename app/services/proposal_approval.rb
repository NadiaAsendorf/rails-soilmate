# Turns the plan Soilmate proposed in a planning chat into a real Plan,
# exactly as the gardener saw it, and links the chat to it.
# New crops the AI added (proposal["new_crops"]) are saved now, waiting for review (CropCreator).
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

  # [{ crop: tomato, area_m2: 4.0 }, ...]; crops deleted since the proposal are skipped.
  # Older proposals for a space without a size have 0 m² crops: then the space is shared evenly.
  def plantings
    chosen = @proposal["crops"].filter_map do |item|
      crop = Crop.find_by(id: item["crop_id"])
      { crop: crop, area_m2: item["area_m2"].to_f } if crop
    end
    chosen += new_crop_plantings
    return chosen if chosen.all? { |planting| planting[:area_m2].positive? }

    PlanBuilder.even_split(@chat.space, chosen.map { |planting| planting[:crop] })
  end

  # Crops the AI added that aren't in our catalog yet: saved now, waiting for an admin's review
  # (CropCreator). One that can't be saved is left out; the rest of the plan still goes ahead.
  def new_crop_plantings
    creator = CropCreator.new(@chat.space)
    @proposal.fetch("new_crops", []).filter_map do |values|
      crop = creator.call(CropSuggestion.new(values))
      { crop: crop, area_m2: values["area_m2"].to_f } if crop
    end
  end
end
