---
paths:
  - "app/services/**"
  - "spec/services/**"
  - "config/initializers/ruby_llm.rb"
  - "spec/support/ai.rb"
  - "app/controllers/{chats,messages}_controller.rb"
  - "app/views/{chats,messages}/**"
---
# AI (ruby_llm) and the chat

Loaded only when working on the files above (see the rules index in CLAUDE.md).

- **AI (ruby_llm, OpenAI)**: configured in `config/initializers/ruby_llm.rb` from `OPENAI_API_KEY` (and optional `AI_MODEL`) in `.env`. Describe the user with `SoilmateContext.new(space).to_prompt` in every prompt. Ask for structured answers with `with_schema(...)` and read `response.parsed`; only accept values that match our own records (e.g. seeded crop names). Rescue `RubyLLM::Error`, `RubyLLM::ConfigurationError`, `RubyLLM::ModelNotFoundError` and `JSON::ParserError` and fall back gracefully. Specs never call the real AI: `spec/support/ai.rb` makes `RubyLLM.chat` raise; AI specs stub it with a fake chat (see `spec/services/ai_crop_picker_spec.rb`). Impact estimates are always calculated by `PlanEstimates.new(plan).call`, whoever picked the crops. Format grams/cents in views with `grams_as_kg` / `cents_as_euros` (`ImpactHelper`).

- **Chat** is our own simple model (not ruby_llm's `acts_as_chat`, whose generator adds ~9 tables we don't need). `ChatReply.new(chat).call(text)` saves the question, replays the history with `add_message`, asks the AI with `ChatInstructions` as system prompt, and saves the answer; on any AI problem it returns an unsaved apology. Answers are plain text (no Markdown) and appended with Turbo Streams (`messages/create.turbo_stream.erb`). One chat per planting: asking about the same crop reopens it. In planning chats `MessagesController` answers with `PlanProposer` instead of `ChatReply`.
