# Soilmate's side of a planning chat: proposes a plan for the chat's space,
# or adjusts the last proposal to what the gardener just wrote.
#
#   question, answer = PlanProposer.new(chat).call               # first proposal
#   question, answer = PlanProposer.new(chat).call("No tomatoes") # refine it
#   question, answer = PlanProposer.new(chat).call(nil, crop_ids: [3, 7]) # crops ticked in the crop picker
#   answer.proposal # => { "title" => ..., "summary" => ..., "crops" => [{ "crop_id", "name", "area_m2" }],
#   #                      "new_crops" => [{ "name", "area_m2", ...CropSuggestion values }] (only when there are any) }
#
# The AI only chooses among crops that fit the space (CropFinder), plus up to 2 crops people grow
# in the gardener's country that aren't in our catalog yet (new_crops: checked by CropSuggestion,
# saved by CropCreator only when the plan is approved; see PlanProposal). If the AI is
# not available, a simple rule-based proposal is made instead, so planning
# always works. Approving a proposal is done by PlanBuilder.
# Liked food that can't be planted now is mentioned in the reply, with when it can.
# A question ("what do I need to buy?") gets an answer without a new proposal.
# "Change my plan": the AI is told which crops are growing in the active plan, those crops stay
# allowed even out of season, and without AI a change keeps the plan instead of starting over.
class PlanProposer
  MAX_CROPS = 5
  MAX_NEW_CROPS = 3 # when changing a growing plan: up to this many on top of what's growing
  NO_CROPS_REPLY = "No crops fit this space right now. Try again next month!".freeze
  # Without AI while changing the running plan ("Change my plan")
  KEEP_PLAN_REPLY = "I can't reach my AI brain right now, so I couldn't change your plan. It stays as it is. " \
                    "Try again in a minute, or tick the crops you want in the crop picker.".freeze

  def initialize(chat, today: Date.today)
    @chat = chat
    @space = chat.space
    @today = today
    @growing = @space.plans.active.first&.growing_plantings || []
    # Crops that fit now, plus the ones already growing: those stay even when their sowing time is over
    @candidates = (CropFinder.new(@space, today: today).call + @growing.map(&:crop)).uniq
    @max_crops = [MAX_CROPS, @growing.size + MAX_NEW_CROPS].max # a full plan can still get more crops
  end

  def call(text = nil, crop_ids: [])
    @wished = @candidates.select { |crop| crop.id.in?(Array(crop_ids).map(&:to_i)) }
    text = "Please make my plan with: #{@wished.map(&:name).to_sentence}." if text.blank? && @wished.any?
    history = @chat.messages.to_a
    question = @chat.messages.create!(role: "user", content: text) if text.present?
    [question, answer_to(history, text)]
  end

  private

  def answer_to(history, text)
    return save_answer(NO_CROPS_REPLY, nil) if @candidates.empty?

    ai_answer = ask_ai(history, text)
    # A question about the plan: just the answer, the proposal above stays
    return save_answer(ai_answer["reply"], nil) if question_answer?(ai_answer)

    proposal, left_out = ai_answer && checked_proposal(ai_answer)
    return save_answer([ai_answer["reply"], left_out].compact.join(" "), proposal) if proposal

    # Without the AI, a change to the running plan can't be understood: keep it rather than start over
    return save_answer(KEEP_PLAN_REPLY, nil) if @chat.plan&.active? && @wished.empty?

    save_answer(fallback_reply, fallback_proposal)
  end

  def question_answer?(ai_answer) = ai_answer.present? && ai_answer["new_plan"] == false && ai_answer["reply"].present?

  def save_answer(reply, proposal)
    @chat.messages.create!(role: "assistant", content: reply, proposal: proposal)
  end

  # --- Asking the AI ---

  def ask_ai(history, text)
    return nil if RubyLLM.config.openai_api_key.blank?

    llm = RubyLLM.chat.with_instructions(instructions).with_schema(PlanningInstructions::ANSWER_SCHEMA)
    history.each { |message| llm.add_message(role: message.role.to_sym, content: history_text(message)) }
    answer = llm.ask(text.presence || "Please propose a first plan for my space.").parsed
    answer.is_a?(Hash) ? answer : nil
  rescue RubyLLM::Error, RubyLLM::ConfigurationError, RubyLLM::ModelNotFoundError, JSON::ParserError => e
    Rails.logger.warn("PlanProposer: using simple rules (#{e.class}: #{e.message})")
    nil
  end

  def instructions
    notes = { liked_later: liked_later, shopping_list: shopping_list, growing: @growing }
    PlanningInstructions.new(@space, @candidates, max_crops: @max_crops, today: @today, notes: notes).to_s
  end

  # Food the gardener likes that doesn't fit now, with the reason: [[crop, "plant Mar–Jun"], ...]
  def liked_later
    @liked_later ||= CropChoices.new(@space, today: @today).call.flat_map { |group| group[:crops] }
                                .select { |choice| choice[:liked] && choice[:reason] }
                                .map { |choice| [choice[:crop], choice[:reason]] }
  end

  # The shopping list for the newest proposal, so the AI can answer "what do I need to buy?"
  def shopping_list
    proposal = @chat.latest_proposal_message&.proposal
    proposal && ShoppingList.for_proposal(@space, proposal).call
  end

  # Earlier proposals are sent back as text, so the AI knows what it proposed
  def history_text(message)
    return message.content unless message.proposal?

    all = message.proposal["crops"] + message.proposal.fetch("new_crops", [])
    crops = all.map { |crop| "#{crop['name']} #{crop['area_m2']} m²" }
    "#{message.content}\n[Proposed plan: #{crops.join(', ')}]"
  end

  # Only crops that may go in, and a sentence for any the AI named that can't (PlanProposal)
  def checked_proposal(answer)
    PlanProposal.new(@space, @candidates, max_crops: @max_crops, today: @today)
                .from_ai(answer, default_title: default_title)
  end

  # --- Without AI ---

  def fallback_proposal
    crops = @wished.presence || @candidates.first(PlanGenerator::MAX_CROPS)
    summary = "A starter plan with #{crops.map(&:name).sort.to_sentence}, picked for your sun and the season."
    PlanProposal.build(default_title, summary, PlanBuilder.even_split(@space, crops))
  end

  def fallback_reply
    reply = "I can't reach my AI brain right now, so here is a starter plan based on simple rules " \
            "(enough sun, right season). You can approve it, or try asking for changes again in a minute."
    [liked_later_text, reply].compact.join(" ")
  end

  # "You like strawberries (plant Jun–Aug), so they're not in this plan yet."
  def liked_later_text
    return nil if liked_later.empty?

    crops = liked_later.map { |crop, reason| "#{crop.name.downcase} (#{reason})" }.to_sentence
    "You like #{crops}, but they can't go in right now, so they're not in this plan yet."
  end

  def default_title = PlanGenerator.default_title(@space, @today)
end
