# Asks the AI which crops suit a gardener best, choosing only from crops
# that already fit their space and the season (the candidates).
#
#   AiCropPicker.new(space, candidates).call
#   # => { crops: [tomato, basil], summary: "Tomatoes and basil love..." }
#   # => nil when the AI is not available or answers something unusable
#
# Returning nil (instead of raising) lets PlanGenerator fall back to the simple
# rules, so creating a plan always works, even without an API key.
class AiCropPicker
  # The shape of the JSON answer we ask the AI for
  ANSWER_SCHEMA = {
    type: "object",
    properties: {
      crop_names: { type: "array", items: { type: "string" } },
      summary: { type: "string" }
    },
    required: %w[crop_names summary],
    additionalProperties: false
  }.freeze

  INSTRUCTIONS = <<~TEXT.freeze
    You are Soilmate, a friendly growing assistant for beginners with a balcony,
    terrace or small garden. Choose crops ONLY from the list you are given,
    spelled exactly as in the list. Prefer crops the gardener likes to eat and
    that suit the time they have. Write the summary to the gardener ("you"),
    in 2 or 3 short, encouraging sentences.
  TEXT

  def initialize(space, candidates, today: Date.today)
    @space = space
    @candidates = candidates
    @today = today
  end

  def call
    return nil if RubyLLM.config.openai_api_key.blank?

    answer = ask_ai
    return nil unless answer.is_a?(Hash)

    crops = crops_named(answer["crop_names"])
    return nil if crops.empty?

    { crops: crops.first(PlanGenerator::MAX_CROPS), summary: answer["summary"].to_s }
  rescue RubyLLM::Error, RubyLLM::ConfigurationError, RubyLLM::ModelNotFoundError, JSON::ParserError => e
    Rails.logger.warn("AiCropPicker: falling back to simple rules (#{e.class}: #{e.message})")
    nil
  end

  private

  def ask_ai
    RubyLLM.chat
           .with_instructions(INSTRUCTIONS)
           .with_schema(ANSWER_SCHEMA)
           .ask(question)
           .parsed
  end

  def question
    <<~TEXT
      #{SoilmateContext.new(@space, today: @today).to_prompt}

      Crops you can choose from (all of them fit the sun and the sowing season): #{@candidates.map(&:name).join(', ')}.
      #{perennials_line}
      Choose up to #{PlanGenerator::MAX_CROPS} crops for this gardener and summarise the plan for them.
    TEXT
  end

  # Crops that give a harvest every year, so the AI can suggest one for a garden
  def perennials_line
    names = @candidates.select(&:perennial?).map(&:name)
    "Of these, perennials (a harvest every year): #{names.join(', ')}." if names.any?
  end

  # Only keep names that match a candidate, so the AI cannot invent crops
  def crops_named(names)
    Array(names).filter_map do |name|
      @candidates.find { |crop| crop.name.casecmp?(name.to_s.strip) }
    end.uniq
  end
end
