# Helpers for the harvest form.
module HarvestsHelper
  # The crops to choose from, grouped by space: [["Berlin Balcony", [basil, kale]], ["Rooftop", [radish]]].
  # With several spaces the same crop can grow in two places, so the form shows the space too.
  def harvest_crop_groups(plantings)
    plantings.group_by { |planting| planting.plan.space }
             .sort_by { |space, _| space.created_at }
             .map { |space, crops| [space.name, crops] }
  end
end
