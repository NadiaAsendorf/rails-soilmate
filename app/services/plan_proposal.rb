# The JSON a planning proposal is saved as (messages.proposal), from a list of plantings.
# Catalog crops go in "crops" (by id); crops the AI added that aren't in our catalog yet
# (CropSuggestion) go in "new_crops" with all their values, until the plan is approved.
#
#   PlanProposal.build(title: "Salad balcony", summary: "...", plantings: [{ crop: tomato, area_m2: 4 }])
#   # => { "title" => ..., "summary" => ..., "crops" => [{ "crop_id", "name", "area_m2" }] }
class PlanProposal
  def self.build(title:, summary:, plantings:)
    catalog, new_ones = plantings.partition { |planting| planting[:crop].is_a?(Crop) }
    proposal = { "title" => title, "summary" => summary, "crops" => catalog.map { |planting| catalog_crop(planting) } }
    return proposal if new_ones.empty?

    proposal.merge("new_crops" => new_ones.map { |planting| new_crop(planting) })
  end

  def self.catalog_crop(planting)
    { "crop_id" => planting[:crop].id, "name" => planting[:crop].name, "area_m2" => planting[:area_m2].to_f }
  end

  def self.new_crop(planting)
    planting[:crop].to_h.merge("area_m2" => planting[:area_m2].to_f)
  end
end
