# The system prompt for a planning chat: how Soilmate should propose and
# refine a plan, which crops it may use, and who the gardener is.
#
#   PlanningInstructions.new(space, candidates, max_crops: 5, notes: { liked_later:, shopping_list:, growing: }).to_s
#
# notes (all optional): liked food that can't be planted now ([[tomato, "plant Mar–Jun"]]), the
# current proposal's shopping list (ShoppingList) and the plantings growing in the space's active plan
# (Plan#growing_plantings, for "Change my plan").
# ANSWER_SCHEMA is the shape of the AI's answer.
class PlanningInstructions
  # new_plan is false when the gardener only asked a question (the plan stays as it is).
  # new_crops: crops from outside our catalog (only when the space's country is known)
  ANSWER_SCHEMA = {
    type: "object",
    properties: {
      reply: { type: "string" },
      new_plan: { type: "boolean" },
      title: { type: "string" },
      summary: { type: "string" },
      crops: {
        type: "array",
        items: {
          type: "object",
          properties: { name: { type: "string" }, area_m2: { type: "number" } },
          required: %w[name area_m2],
          additionalProperties: false
        }
      },
      new_crops: { type: "array", items: CropSuggestion::SCHEMA }
    },
    required: %w[reply new_plan title summary crops new_crops],
    additionalProperties: false
  }.freeze

  # The most crops from outside our catalog the AI may add to one plan (new_crops)
  MAX_AI_ADDED_CROPS = 2

  def initialize(space, candidates, max_crops:, today: Date.today, notes: {})
    @space = space
    @candidates = candidates
    @max_crops = max_crops
    @today = today
    @liked_later = notes.fetch(:liked_later, [])
    @shopping_list = notes[:shopping_list]
    @growing = notes.fetch(:growing, [])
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
      #{new_crops_rule}
      - The title is short; the summary is 2 sentences written to the gardener ("you").
      - The reply is plain text (no Markdown), 2 to 4 sentences, and ends by asking
        whether they want to approve the plan or change something.
      - Set new_plan to true when you propose or change the plan. When the gardener only
        asks a question (what to buy, how to sow...), answer it in the reply, set new_plan to false
        and repeat the current plan unchanged in title, summary and crops.
      #{current_plan_line}
      #{liked_later_line}
      #{shopping_list_text}

      #{SoilmateContext.new(@space, today: @today).to_prompt}
    TEXT
  end

  private

  # Without this the AI only sees the chat, which may not match what was really planted,
  # and it suggested crops that were already growing
  def current_plan_line
    return "" if @growing.empty?

    crops = @growing.map { |planting| "#{planting.crop.name} (#{planting.area_m2.to_f} m², #{planting.growth_stage})" }
    "- The gardener's plan is already growing now: #{crops.join(', ')}. Start from this plan: when they ask " \
      "to add a crop, keep all of these and add crops that are NOT in this list. Only remove or swap a crop " \
      "when they ask for it."
  end

  # Liked food that can't be planted now: say it was considered, why not, and when
  def liked_later_line
    return "" if @liked_later.empty?

    crops = @liked_later.map { |crop, reason| "#{crop.name} (#{reason})" }.join(", ")
    "- The gardener likes #{crops}, but these can't go in the plan right now. In your reply, say kindly " \
      "that you took their wishes into account, why these aren't in the plan yet and when they can be planted."
  end

  # What to buy for the current proposal, so "what do I need?" gets exact amounts
  def shopping_list_text
    return "" if @shopping_list.nil?

    lines = (@shopping_list[:plants] + @shopping_list[:supplies]).map do |item|
      "  - #{item[:name]}: #{item[:amount]}#{" (#{item[:note]})" if item[:note]}"
    end
    "Shopping list for the current plan (use these amounts when asked what to buy):\n#{lines.join("\n")}"
  end

  # New crops from outside the catalog: only crops people really grow at home in the gardener's
  # country, never one we already have under another name (cebolinha is Chives)
  def new_crops_rule
    return "- new_crops is always an empty list." if @space.region.nil?

    "- You may add up to #{MAX_AI_ADDED_CROPS} crops to new_crops that are NOT in the list above, only if people " \
      "in #{@space.region.name} commonly grow them at home and they suit this space and the season now. " \
      "Count them in the crops and the area. Give the English name in name and the local name in local_name, " \
      "LOCAL planting months (null = any time), and prices in euro cents per kg. " \
      "Never add a crop we already have under another name. Crops we already have: #{known_crop_names}. " \
      "Leave new_crops empty when the list above is enough."
  end

  def known_crop_names
    Crop.order(:name).pluck(:name).join(", ")
  end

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
    value = @space.planning_area_m2.to_f # a typical size when the gardener gave none
    (value % 1).zero? ? value.to_i.to_s : value.to_s
  end
end
