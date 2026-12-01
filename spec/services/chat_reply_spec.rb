require "rails_helper"

RSpec.describe ChatReply do
  let(:chat) { create(:chat, title: "Ask Soilmate") }
  let(:fake_chat) { instance_double(RubyLLM::Chat) }

  before do
    allow(RubyLLM.config).to receive(:openai_api_key).and_return("test-key")
    allow(RubyLLM).to receive(:chat).and_return(fake_chat)
    allow(fake_chat).to receive(:with_instructions).and_return(fake_chat)
    allow(fake_chat).to receive(:add_message)
    allow(fake_chat).to receive(:ask) { instance_double(RubyLLM::Message, content: "Water less often.") }
  end

  def reply(content = "Why are my basil leaves yellow?")
    described_class.new(chat).call(content)
  end

  it "saves the question and Soilmate's answer" do
    question, answer = reply

    expect(question).to have_attributes(role: "user", content: "Why are my basil leaves yellow?")
    expect(answer).to have_attributes(role: "assistant", content: "Water less often.")
    expect(chat.messages.count).to eq(2)
  end

  it "gives the AI the gardener's context and the earlier conversation" do
    create(:message, chat: chat, role: "user", content: "Hi!")
    create(:message, chat: chat, role: "assistant", content: "Hello Elena!")

    reply

    expect(fake_chat).to have_received(:with_instructions).with(a_string_including("You are Soilmate"))
    expect(fake_chat).to have_received(:add_message).with(role: :user, content: "Hi!")
    expect(fake_chat).to have_received(:add_message).with(role: :assistant, content: "Hello Elena!")
    expect(fake_chat).to have_received(:ask).with("Why are my basil leaves yellow?")
  end

  it "names a general chat after its first question" do
    reply

    expect(chat.reload.title).to eq("Why are my basil leaves yellow?")
  end

  it "keeps the title of a chat about a planting" do
    chat.update!(title: "About your basil")

    reply

    expect(chat.reload.title).to eq("About your basil")
  end

  describe "when the AI is not available" do
    before { allow(fake_chat).to receive(:ask).and_raise(RubyLLM::ServiceUnavailableError) }

    it "keeps the question and answers with an apology that is not saved" do
      question, answer = reply

      expect(question).to be_persisted
      expect(answer).not_to be_persisted
      expect(answer.content).to include("can't answer right now")
    end
  end

  it "does not call the AI without an API key" do
    allow(RubyLLM.config).to receive(:openai_api_key).and_return(nil)

    _question, answer = reply

    expect(RubyLLM).not_to have_received(:chat)
    expect(answer.content).to include("can't answer right now")
  end
end
