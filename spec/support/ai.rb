# Safety net: specs never call the real AI (slow, costs money, different every time),
# even when a developer has OPENAI_API_KEY in their .env.
# Specs that test AI code replace RubyLLM.chat (or RubyLLM.paint, for images) with a fake themselves.
RSpec.configure do |config|
  config.before do
    allow(RubyLLM).to receive(:chat).and_raise(RubyLLM::ConfigurationError, "Real AI calls are disabled in specs")
    allow(RubyLLM).to receive(:paint).and_raise(RubyLLM::ConfigurationError, "Real AI images are disabled in specs")
  end
end
