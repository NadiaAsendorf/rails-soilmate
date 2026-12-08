# Saves a crop the AI proposed (CropSuggestion) when the gardener approves the plan.
# The crop waits for an admin's review ("pending"): until then only this gardener gets it.
# Also saves how it grows in the gardener's region (CropRegion) and asks for an AI photo.
#
#   crop = CropCreator.new(space).call(suggestion) # => the Crop, or nil
#
# A crop that already exists with that name is reused (adding this region if it's new there),
# so the catalog never has the same plant twice. A rejected crop is never brought back.
class CropCreator
  def initialize(space)
    @space = space
    @region = space.region
  end

  def call(suggestion)
    return nil if @region.nil? || !suggestion.valid?

    crop = Crop.where("LOWER(name) = ?", suggestion.name.downcase).first
    return nil if crop&.rejected?

    Crop.transaction do
      crop ||= create_crop(suggestion)
      crop.crop_regions.find_or_create_by!(region: @region) do |local|
        local.assign_attributes(suggestion.region_attributes)
      end
    end
    crop
  end

  private

  def create_crop(suggestion)
    crop = Crop.create!(suggestion.crop_attributes.merge(source: "ai", status: "pending", suggested_by: @space.user,
                                                         **impact_factors(suggestion.category)))
    CropPhotoJob.perform_later(crop.id) # the photo takes 10–30 s, so it is made in the background
    crop
  end

  # CO₂ and plastic saved per kg: the average of the catalog crops of the same category
  # (the AI can't know these well). Rough, like all impact numbers ("≈ this season").
  def impact_factors(category)
    similar = Crop.source_catalog.where(category: category)
    { co2_g_per_kg: similar.average(:co2_g_per_kg)&.round || 1000,
      plastic_g_per_kg: similar.average(:plastic_g_per_kg)&.round || 20 }
  end
end
