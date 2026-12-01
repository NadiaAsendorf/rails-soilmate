# Sends the gardener's question to Soilmate and saves the conversation.
#
#   question, answer = ChatReply.new(chat).call("Why are my basil leaves yellow?")
#
# The question is always saved. If the AI cannot answer (no API key, network
# or provider problem), the answer is a friendly apology that is NOT saved,
# so it never ends up in the conversation history sent to the AI.
class ChatReply
  SORRY = "Sorry, I can't answer right now. Please try again in a minute.".freeze

  def initialize(chat)
    @chat = chat
  end

  def call(content)
    history = @chat.messages.to_a
    question = @chat.messages.create!(role: "user", content: content)
    name_chat_after(content) if history.empty?

    answer_text = ask_ai(history, content)
    answer = if answer_text
               @chat.messages.create!(role: "assistant", content: answer_text)
             else
               Message.new(chat: @chat, role: "assistant", content: SORRY)
             end

    [question, answer]
  end

  private

  def ask_ai(history, content)
    return nil if RubyLLM.config.openai_api_key.blank?

    llm = RubyLLM.chat.with_instructions(ChatInstructions.new(@chat).to_s)
    history.each { |message| llm.add_message(role: message.role.to_sym, content: message.content) }
    llm.ask(content).content.presence
  rescue RubyLLM::Error, RubyLLM::ConfigurationError, RubyLLM::ModelNotFoundError => e
    Rails.logger.warn("ChatReply: no answer (#{e.class}: #{e.message})")
    nil
  end

  # A general chat starts as "Ask Soilmate"; its first question makes a better title
  def name_chat_after(content)
    return unless @chat.title == Chat.title_for(nil)

    @chat.update!(title: content.truncate(60))
  end
end
