# AI provider setup. Put OPENAI_API_KEY in your .env file (never commit it).
# AI_MODEL is optional; it lets us try another model without changing code.
RubyLLM.configure do |config|
  config.openai_api_key = ENV.fetch("OPENAI_API_KEY", nil)
  config.default_model = ENV.fetch("AI_MODEL", "gpt-5.4-mini")
  # Heroku stops a page after 30 seconds: give up on a slow answer before that (no retries),
  # and the app falls back to its rules. Slow work (the weeks of care) runs in a job.
  config.request_timeout = 20
  config.max_retries = 0
end
