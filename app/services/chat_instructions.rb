# The system prompt for a Soilmate chat: who Soilmate is, how to answer,
# and everything we know about this gardener, their space and their plants.
#
#   ChatInstructions.new(chat).to_s
class ChatInstructions
  PERSONA = <<~TEXT.freeze
    You are Soilmate, a friendly growing assistant for beginner urban gardeners
    with a balcony, terrace or small garden. Give short, practical answers
    (a few sentences or a short list) that a beginner can act on today.
    Use what you know about their space and plants below.
    Only answer questions about growing plants and food: their garden, crops, care, pests, soil,
    harvests, seeds, compost and cooking what they grow. If a question is about anything else
    (going out, travel, news, coding, homework...), do not answer it, not even partly: reply with
    one short friendly sentence that you only help with growing, then ask what they would like to
    know about their plants (you can suggest one thing from their tasks or crops below).
    If you are not sure about a gardening answer, say so instead of guessing.
    Write plain text without Markdown (no ** or #). For a list, start each line with "- ".
  TEXT

  def initialize(chat, today: Date.today)
    @chat = chat
    @today = today
    @space = find_space
    @plan = find_plan
  end

  def to_s
    [PERSONA, gardener_section, plan_section, tasks_section, focus_section].compact.join("\n")
  end

  private

  # The planting's space, or else the gardener's most recent space
  def find_space
    return @chat.planting.plan.space if @chat.planting

    @chat.user.spaces.order(:created_at).last
  end

  # The planting's plan, or else the space's most recent active plan
  def find_plan
    return @chat.planting.plan if @chat.planting
    return nil if @space.nil?

    @space.plans.active.order(:created_at).last
  end

  def gardener_section
    return "The gardener has not described their growing space yet." if @space.nil?

    "About the gardener:\n#{SoilmateContext.new(@space, today: @today).to_prompt}"
  end

  def plan_section
    return nil if @plan.nil?

    crops = @plan.plantings.includes(:crop).map { |planting| describe(planting) }
    "Active plan \"#{@plan.title}\": #{crops.join(', ').presence || 'nothing planted yet'}."
  end

  def tasks_section
    return nil if @plan.nil?

    tasks = @plan.tasks.where(due_on: @today).map { |task| "#{task.title} (#{task.status})" }
    return nil if tasks.empty?

    "Their tasks today: #{tasks.join(', ')}."
  end

  def focus_section
    return nil if @chat.planting.nil?

    "This conversation is about their #{describe(@chat.planting)}."
  end

  # "Basil (seedling, has issues, planted on 1 March 2027)"
  def describe(planting)
    details = [planting.growth_stage(@today)]
    details << "has issues the gardener wants help with" if planting.struggling?
    details << "died" if planting.died?
    details << "planted on #{planting.planted_on.strftime('%-d %B %Y')}" if planting.planted_on
    "#{planting.crop.name} (#{details.join(', ')})"
  end
end
