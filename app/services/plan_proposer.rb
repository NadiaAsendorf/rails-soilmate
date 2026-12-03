# Soilmate's side of a planning chat: proposes a plan for the chat's space,
# or adjusts the last proposal to what the gardener just wrote.
#
#   question, answer = PlanProposer.new(chat).call               # first proposal
#   question, answer = PlanProposer.new(chat).call("No tomatoes") # refine it
#   answer.proposal # => { "title" => ..., "summary" => ..., "crops" => [{ "crop_id", "name", "area_m2" }] }
#
# The AI only chooses among crops that fit the space (CropFinder). If the AI is
# not available, a simple rule-based proposal is made instead, so planning
# always works. Approving a proposal is done by PlanBuilder.
class PlanProposer
  MAX_CROPS = 5

  ANSWER_SCHEMA = {
    type: "object",
    properties: {
      reply: { type: "string" },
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
      }
    },
    required: %w[reply title summary crops],
    additionalProperties: false
  }.freeze

  def initialize(chat, today: Date.today)
    @chat = chat
    @space = chat.space
    @today = today
    @candidates = CropFinder.new(@space, today: today).call
  end

  def call(text = nil)
    history = @chat.messages.to_a
    question = @chat.messages.create!(role: "user", content: text) if text.present?
    [question, answer_to(history, text)]
  end

  private

  def answer_to(history, text)
    if @candidates.empty?
      return @chat.messages.create!(role: "assistant",
                                    content: "No crops fit this space right now. Try again next month!")
    end

    ai_answer = ask_ai(history, text)
    proposal = ai_answer && proposal_from(ai_answer)
    return save_answer(ai_answer["reply"], proposal) if proposal

    save_answer(fallback_reply, fallback_proposal)
  end

  def save_answer(reply, proposal)
    @chat.messages.create!(role: "assistant", content: reply, proposal: proposal)
  end

  # --- Asking the AI ---

  def ask_ai(history, text)
    return nil if RubyLLM.config.openai_api_key.blank?

    instructions = PlanningInstructions.new(@space, @candidates, max_crops: MAX_CROPS, today: @today).to_s
    llm = RubyLLM.chat.with_instructions(instructions).with_schema(ANSWER_SCHEMA)
    history.each { |message| llm.add_message(role: message.role.to_sym, content: history_text(message)) }
    answer = llm.ask(text.presence || "Please propose a first plan for my space.").parsed
    answer.is_a?(Hash) ? answer : nil
  rescue RubyLLM::Error, RubyLLM::ConfigurationError, RubyLLM::ModelNotFoundError, JSON::ParserError => e
    Rails.logger.warn("PlanProposer: using simple rules (#{e.class}: #{e.message})")
    nil
  end

  # Earlier proposals are sent back as text, so the AI knows what it proposed
  def history_text(message)
    return message.content unless message.proposal?

    crops = message.proposal["crops"].map { |crop| "#{crop['name']} #{crop['area_m2']} m²" }
    "#{message.content}\n[Proposed plan: #{crops.join(', ')}]"
  end

  # --- Turning the AI answer into a safe proposal ---

  def proposal_from(answer)
    crops = Array(answer["crops"]).map { |item| [find_candidate(item["name"]), item["area_m2"]] }
    crops = crops.reject { |crop, _area| crop.nil? }.uniq(&:first).first(MAX_CROPS)
    return nil if crops.empty?

    build_proposal(answer["title"].presence || default_title, answer["summary"].to_s, areas_for(crops))
  end

  def find_candidate(name)
    @candidates.find { |crop| crop.name.casecmp?(name.to_s.strip) }
  end

  # Keep the AI's areas only if they are all positive and fit in the space
  def areas_for(crops_with_areas)
    areas = crops_with_areas.map { |_crop, area| area.to_f }
    fits = areas.all?(&:positive?) && areas.sum <= @space.area_m2.to_f
    return crops_with_areas.map { |crop, area| { crop: crop, area_m2: crop.fit_area(area.to_f) } } if fits

    PlanBuilder.even_split(@space, crops_with_areas.map(&:first))
  end

  def build_proposal(title, summary, plantings)
    {
      "title" => title,
      "summary" => summary,
      "crops" => plantings.map do |planting|
        { "crop_id" => planting[:crop].id, "name" => planting[:crop].name, "area_m2" => planting[:area_m2].to_f }
      end
    }
  end

  # --- Without AI ---

  def fallback_proposal
    crops = @candidates.first(PlanGenerator::MAX_CROPS)
    summary = "A starter plan with #{crops.map(&:name).sort.to_sentence}, picked for your sun and the season."
    build_proposal(default_title, summary, PlanBuilder.even_split(@space, crops))
  end

  def fallback_reply
    "I can't reach my AI brain right now, so here is a starter plan based on simple rules " \
      "(enough sun, right season). You can approve it, or try asking for changes again in a minute."
  end

  def default_title
    PlanGenerator.default_title(@space, @today)
  end
end
