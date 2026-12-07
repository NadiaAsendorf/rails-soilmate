require "rails_helper"

# Heroku cuts a page off after 30 seconds: an AI answer that takes longer must fail fast,
# so the app can fall back to its rules instead of crashing
RSpec.describe "RubyLLM settings" do
  it "gives up on a slow AI answer well within Heroku's 30 seconds, without retrying" do
    expect(RubyLLM.config.request_timeout).to be <= 20
    expect(RubyLLM.config.max_retries).to eq(0)
  end
end
