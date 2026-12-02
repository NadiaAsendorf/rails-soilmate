# Asks the AI to plan the next three weeks of care tasks, with step-by-step guides.
#
#   AiCareTasks.new(plan, plantings).call
#   # => [{ planting:, title:, due_on:, kind:, ..., steps: [{ title:, body:, callout_kind:, callout_text: }] }]
#   # => nil when the AI isn't available or gives nothing usable (the rules are used instead)
#
# Every value from the AI is checked: tasks must be for a crop in the plan and
# within the next three weeks, and unknown values get safe defaults.
class AiCareTasks
  MAX_TASKS = 60
  MAX_STEPS = 5
  KINDS = %w[care watering maintenance].freeze # weather alerts come from the weather job, not the AI
  TIMES = %w[morning afternoon evening anytime].freeze
  PRIORITIES = %w[normal important].freeze

  STEP_SCHEMA = {
    type: "object",
    properties: {
      title: { type: "string" }, body: { type: "string" },
      callout_kind: { type: "string", enum: %w[none tip warning] }, callout_text: { type: "string" }
    },
    required: %w[title body callout_kind callout_text], additionalProperties: false
  }.freeze

  TASK_SCHEMA = {
    type: "object",
    properties: {
      crop: { type: "string" }, title: { type: "string" }, description: { type: "string" },
      day: { type: "integer" }, time_of_day: { type: "string", enum: TIMES },
      duration_min: { type: "integer" }, priority: { type: "string", enum: PRIORITIES },
      kind: { type: "string", enum: KINDS }, tools_required: { type: "string" },
      steps: { type: "array", items: STEP_SCHEMA }
    },
    required: %w[crop title description day time_of_day duration_min priority kind tools_required steps],
    additionalProperties: false
  }.freeze

  ANSWER_SCHEMA = {
    type: "object",
    properties: { tasks: { type: "array", items: TASK_SCHEMA } },
    required: %w[tasks], additionalProperties: false
  }.freeze

  def initialize(plan, plantings, today: Date.today)
    @plan = plan
    @plantings = plantings
    @today = today
  end

  def call
    return nil if RubyLLM.config.openai_api_key.blank?

    answer = ask_ai
    return nil unless answer.is_a?(Hash)

    tasks = Array(answer["tasks"]).first(MAX_TASKS).filter_map { |item| task_from(item) }
    tasks.presence
  rescue RubyLLM::Error, RubyLLM::ConfigurationError, RubyLLM::ModelNotFoundError, JSON::ParserError => e
    Rails.logger.warn("AiCareTasks: using simple rules (#{e.class}: #{e.message})")
    nil
  end

  private

  def ask_ai
    RubyLLM.chat
           .with_instructions(CareTaskInstructions.new(@plan, @plantings, today: @today).to_s)
           .with_schema(ANSWER_SCHEMA)
           .ask("Plan the care tasks for the next #{CareTaskRules::HORIZON_DAYS} days.")
           .parsed
  end

  # A task from the AI, or nil if it doesn't fit our plan
  def task_from(item)
    planting = @plantings.find { |candidate| candidate.crop.name.casecmp?(item["crop"].to_s.strip) }
    day = Integer(item["day"], exception: false)
    return nil if planting.nil? || day.nil? || !day.between?(0, CareTaskRules::HORIZON_DAYS)
    return nil if item["title"].blank?

    { planting: planting, due_on: @today + day }.merge(checked_values(item))
  end

  def checked_values(item)
    {
      title: item["title"].to_s.strip.truncate(80), description: item["description"].to_s.strip,
      time_of_day: allowed(item["time_of_day"], TIMES, "anytime"), duration_min: duration(item["duration_min"]),
      priority: allowed(item["priority"], PRIORITIES, "normal"), kind: allowed(item["kind"], KINDS, "care"),
      tools_required: item["tools_required"].to_s.strip.presence, steps: steps_from(item["steps"])
    }
  end

  def steps_from(items)
    Array(items).first(MAX_STEPS).filter_map do |step|
      next if step["title"].blank? || step["body"].blank?

      callout = allowed(step["callout_kind"], %w[tip warning], nil)
      { title: step["title"].to_s.strip.truncate(80), body: step["body"].to_s.strip,
        callout_kind: callout, callout_text: (step["callout_text"].to_s.strip.presence if callout) }
    end
  end

  def allowed(value, options, default)
    options.include?(value.to_s) ? value.to_s : default
  end

  # Minutes between 1 and 120; anything else becomes 10
  def duration(value)
    minutes = Integer(value, exception: false)
    minutes&.between?(1, 120) ? minutes : 10
  end
end
