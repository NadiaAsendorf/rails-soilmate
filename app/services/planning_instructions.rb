# The system prompt for a planning chat: how Soilmate should propose and
# refine a plan, which crops it may use, and who the gardener is.
#
#   PlanningInstructions.new(space, candidates, max_crops: 5).to_s
class PlanningInstructions
  def initialize(space, candidates, max_crops:, today: Date.today)
    @space = space
    @candidates = candidates
    @max_crops = max_crops
    @today = today
  end

  def to_s
    <<~TEXT
      You are Soilmate, a friendly growing assistant for beginner urban gardeners.
      You are making a growing plan together with the gardener: propose a plan, then
      change it to match their feedback. Rules for the plan:
      - Use ONLY these crops, spelled exactly like this: #{@candidates.map(&:name).join(', ')}.
      #{perennials_line}
      #{max_area_line}
      - Choose 1 to #{@max_crops} crops. The areas together must not exceed #{area} m².
      - The title is short; the summary is 2 sentences written to the gardener ("you").
      - The reply is plain text (no Markdown), 2 to 4 sentences, and ends by asking
        whether they want to approve the plan or change something.

      #{SoilmateContext.new(@space, today: @today).to_prompt}
    TEXT
  end

  private

  # Lets the AI suggest crops that give a harvest every year (good for gardens and allotments)
  def perennials_line
    names = @candidates.select(&:perennial?).map(&:name)
    return "" if names.empty?

    "- Perennials (they come back and give a harvest every year): #{names.join(', ')}. " \
      "Suggest one when the gardener has a garden or wants something that lasts."
  end

  # Tray crops (pea shoots, cress...) only need a couple of seed trays
  def max_area_line
    limited = @candidates.select(&:max_area_m2).map { |crop| "#{crop.name} at most #{crop.max_area_m2.to_f} m²" }
    return "" if limited.empty?

    "- These grow in seed trays or kits, so keep them small: #{limited.join(', ')}."
  end

  # 6.0 => "6", 6.5 => "6.5"
  def area
    value = @space.area_m2.to_f
    (value % 1).zero? ? value.to_i.to_s : value.to_s
  end
end
