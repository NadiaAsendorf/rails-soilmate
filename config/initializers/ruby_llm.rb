# AI provider setup. Put OPENAI_API_KEY in your .env file (never commit it).
# AI_MODEL is optional; it lets us try another model without changing code.
RubyLLM.configure do |config|
  config.openai_api_key = ENV.fetch("OPENAI_API_KEY", nil)
  config.default_model = ENV.fetch("AI_MODEL", "gpt-5.4-mini")
end
