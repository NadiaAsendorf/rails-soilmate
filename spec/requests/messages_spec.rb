require "rails_helper"

RSpec.describe "Messages", type: :request do
  let(:user) { create(:user) }
  let(:chat) { create(:chat, user: user) }

  before { sign_in user }

  def ask(content, target_chat: chat, format: :turbo_stream)
    headers = format == :turbo_stream ? { "Accept" => "text/vnd.turbo-stream.html" } : {}
    post chat_messages_path(target_chat), params: { message: { content: content } }, headers: headers
  end

  context "when Soilmate answers" do
    let(:question) { build(:message, chat: chat, role: "user", content: "Why are my leaves yellow?") }
    let(:answer) { build(:message, chat: chat, role: "assistant", content: "Probably too much water.") }

    before do
      allow(ChatReply).to receive(:new).and_return(instance_double(ChatReply, call: [question, answer]))
    end

    it "adds the question and the answer to the page without reloading it" do
      ask("Why are my leaves yellow?")

      expect(response.media_type).to eq("text/vnd.turbo-stream.html")
      expect(response.body).to include("Why are my leaves yellow?", "Probably too much water.")
      expect(ChatReply).to have_received(:new).with(chat)
    end

    it "goes back to the chat when the browser does not use Turbo" do
      ask("Why are my leaves yellow?", format: :html)

      expect(response).to redirect_to(chat_path(chat))
    end
  end

  it "shows an apology when the AI is not available, and keeps the question" do
    ask("Why are my leaves yellow?")

    expect(response.body).to include("can't answer right now")
    expect(chat.messages.pluck(:content)).to eq(["Why are my leaves yellow?"])
  end

  it "does nothing with an empty question" do
    expect { ask("   ") }.not_to change(Message, :count)
    expect(response).to redirect_to(chat_path(chat))
  end

  it "does not let me write in someone else's chat" do
    expect { ask("Hello", target_chat: create(:chat)) }.not_to change(Message, :count)
    expect(response).to redirect_to(root_path)
  end
end
