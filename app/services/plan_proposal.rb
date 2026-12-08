# Turns the AI's answer in a planning chat into a proposal we can trust (used by PlanProposer):
# only crops that may go in (candidates), at most max_crops, and areas that fit the space.
# Crops the AI named that can't go in are left out, with a sentence saying why, so the reply
# never claims a crop the plan doesn't show.
#
#   proposal, left_out = PlanProposal.new(space, candidates, max_crops: 5).from_ai(answer, default_title: "...")
#   proposal # => { "title", "summary", "crops" => [{ "crop_id", "name", "area_m2" }] } or nil
#   left_out # => "Strawberries (plant Jun–Aug) can't go in the plan right now." or nil
class PlanProposal
  # { "title" => ..., "summary" => ..., "crops" => [...] } from [{ crop:, area_m2: }, ...]
  def self.build(title, summary, plantings)
    crops = plantings.map do |planting|
      { "crop_id" => planting[:crop].id, "name" => planting[:crop].name, "area_m2" => planting[:area_m2].to_f }
    end
    { "title" => title, "summary" => summary, "crops" => crops }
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
    crops = crops.uniq(&:first).first(@max_crops)
    left_out = left_out_text(names - crops.map { |crop, _area| crop.name })
    return [nil, left_out] if crops.empty?

    [self.class.build(answer["title"].presence || default_title, answer["summary"].to_s, areas_for(crops)), left_out]
  end

  private

  def find_candidate(name)
    @candidates.find { |crop| crop.name.casecmp?(name.to_s.strip) }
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
