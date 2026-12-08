# Turns the AI's answer in a planning chat into a proposal we can trust (used by PlanProposer):
# only crops that may go in (candidates), at most max_crops, and areas that fit the space.
# Crops the AI named that can't go in are left out, with a sentence saying why, so the reply
# never claims a crop the plan doesn't show.
# The AI may also add up to 2 crops people grow in the gardener's country that aren't in our catalog
# (answer["new_crops"], checked by CropSuggestion): they go in "new_crops" with all their values,
# and CropCreator saves them only when the plan is approved.
#
#   proposal, left_out = PlanProposal.new(space, candidates, max_crops: 5).from_ai(answer, default_title: "...")
#   proposal # => { "title", "summary", "crops" => [{ "crop_id", "name", "area_m2" }],
#   #             "new_crops" => [{ "name", "area_m2", ...CropSuggestion values }] (only when there are any) }
#   left_out # => "Strawberries (plant Jun–Aug) can't go in the plan right now." or nil
class PlanProposal
  # The JSON from [{ crop:, area_m2: }, ...]: catalog crops by id in "crops",
  # new crops from the AI (CropSuggestion) in "new_crops"
  def self.build(title, summary, plantings)
    catalog, new_ones = plantings.partition { |planting| planting[:crop].is_a?(Crop) }
    crops = catalog.map do |planting|
      { "crop_id" => planting[:crop].id, "name" => planting[:crop].name, "area_m2" => planting[:area_m2].to_f }
    end
    proposal = { "title" => title, "summary" => summary, "crops" => crops }
    return proposal if new_ones.empty?

    proposal.merge("new_crops" => new_ones.map { |item| item[:crop].to_h.merge("area_m2" => item[:area_m2].to_f) })
  end

  def initialize(space, candidates, max_crops:, today: Date.today)
    @space = space
    @candidates = candidates
    @max_crops = max_crops
    @today = today
  end

  def from_ai(answer, default_title:)
    names = Array(answer["crops"]).map { |item| item["name"].to_s.strip }
    crops = Array(answer["crops"]).filter_map do |item|
      crop = find_candidate(item["name"])
      [crop, item["area_m2"]] if crop
    end
    crops += new_crops_from(answer)
    crops = crops.uniq { |crop, _area| crop.name.downcase }.first(@max_crops)
    left_out = left_out_text(names - crops.map { |crop, _area| crop.name })
    return [nil, left_out] if crops.empty?

    [self.class.build(answer["title"].presence || default_title, answer["summary"].to_s, areas_for(crops)), left_out]
  end

  private

  def find_candidate(name)
    @candidates.find { |crop| crop.name.casecmp?(name.to_s.strip) }
  end

  # The new crops the AI added, as [crop_or_suggestion, area] pairs: valid ones, at most 2, and only
  # when we know the space's country. A "new" crop we already have becomes that crop (if it fits now).
  def new_crops_from(answer)
    return [] if @space.region.nil?

    suggestions = CropSuggestion.valid_list(answer["new_crops"]).first(PlanningInstructions::MAX_AI_ADDED_CROPS)
    suggestions.filter_map do |suggestion|
      crop = suggestion.known? ? find_candidate(suggestion.name) : suggestion
      [crop, suggestion.area_m2] if crop
    end
  end

  # Keep the AI's areas only if they are all positive and fit in the space
  def areas_for(crops_with_areas)
    areas = crops_with_areas.map { |_crop, area| area.to_f }
    fits = areas.all?(&:positive?) && areas.sum <= @space.planning_area_m2.to_f
    return crops_with_areas.map { |crop, area| { crop: crop, area_m2: crop.fit_area(area.to_f) } } if fits

    PlanBuilder.even_split(@space, crops_with_areas.map(&:first))
  end

  # "Strawberries (plant Jun–Aug) can't go in the plan right now." Names not in our catalog are skipped.
  def left_out_text(names)
    finder = CropFinder.new(@space, today: @today)
    reasons = names.filter_map do |name|
      crop = Crop.find_by("LOWER(name) = ?", name.downcase)
      reason = crop && finder.reason_against(crop)
      "#{crop.name} (#{reason})" if reason
    end
    "#{reasons.to_sentence} can't go in the plan right now." if reasons.any?
  end
end
