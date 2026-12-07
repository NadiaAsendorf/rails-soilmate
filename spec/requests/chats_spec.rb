require "rails_helper"

RSpec.describe "Chats", type: :request do
  let(:user) { create(:user) }
  let(:planting) do
    create(:planting, plan: create(:plan, space: create(:space, user: user)), crop: create(:crop, name: "Basil"))
  end

  it "sends visitors to the login page" do
    get chats_path

    expect(response).to redirect_to(new_user_session_path)
  end

  context "when logged in" do
    before { sign_in user }

    describe "GET /chats" do
      it "lists only my chats" do
        create(:chat, user: user, title: "My basil question")
        create(:chat, title: "Not my chat")

        get chats_path

        expect(response.body).to include("My basil question")
        expect(response.body).not_to include("Not my chat")
      end
    end

    describe "POST /chats" do
      it "starts a general chat" do
        expect { post chats_path }.to change(Chat, :count).by(1)

        expect(response).to redirect_to(chat_path(Chat.last))
        expect(Chat.last).to have_attributes(user: user, title: "Ask Soilmate", planting: nil)
      end

      it "starts a chat about one of my plantings" do
        post chats_path, params: { planting_id: planting.id }

        expect(Chat.last).to have_attributes(planting: planting, title: "About your basil")
      end

      it "reopens the existing chat about the same planting" do
        existing = create(:chat, user: user, planting: planting, title: "About your basil")

        expect { post chats_path, params: { planting_id: planting.id } }.not_to change(Chat, :count)
        expect(response).to redirect_to(chat_path(existing))
      end

      it "does not start a chat about someone else's planting" do
        expect { post chats_path, params: { planting_id: create(:planting).id } }.not_to change(Chat, :count)
        expect(response).to redirect_to(root_path)
      end
    end

    describe "GET /chats/:id" do
      it "shows the conversation" do
        chat = create(:chat, user: user)
        create(:message, chat: chat, content: "Is it too cold for basil?")

        get chat_path(chat)

        expect(response).to have_http_status(:ok)
        expect(response.body).to include("Is it too cold for basil?")
      end

      # Enter sends the message (submit_on_enter_controller.js), Shift+Enter adds a new line
      it "sends the message with Enter" do
        chat = create(:chat, user: user)

        get chat_path(chat)

        # In HTML the "->" of a Stimulus action is written as "-&gt;"
        expect(response.body).to include('data-controller="submit-on-enter"',
                                         "keydown.enter-&gt;submit-on-enter#submit",
                                         'enterkeyhint="send"', "Shift + Enter")
      end

      it "shows which crop a chat about a planting is about" do
        chat = create(:chat, user: user, planting: planting, title: "About your basil")

        get chat_path(chat)

        expect(response).to have_http_status(:ok)
        expect(response.body).to include("Basil", planting.plan.title)
      end

      it "does not show someone else's chat" do
        get chat_path(create(:chat))

        expect(response).to redirect_to(root_path)
      end
    end
  end

  # Laptops: the floating AI button opens the chat in the side panel that slides in from the right
  # (side_panel_controller.js); phones go to the chat page as before
  describe "the AI chat panel" do
    before { sign_in user }

    it "has an empty panel on other pages, opened by the floating button" do
      get chats_path

      expect(response.body).to include('<turbo-frame id="side_panel"', 'data-controller="confirm-dialog side-panel"',
                                       "submit-&gt;side-panel#open")
    end

    it "wraps the chat page in the panel's frame once, with links and forms leaving the frame" do
      chat = create(:chat, user: user)

      get chat_path(chat)

      expect(response.body.scan('<turbo-frame id="side_panel"').size).to eq(1)
      expect(response.body).to match(/<turbo-frame id="side_panel"[^>]*target="_top"/)
      expect(response.body).to include("message_form")
    end
  end

  # The AI's colour (coral, like the floating ✨ button) for starting a new question
  describe "the My chats page" do
    before { sign_in user }

    it "has a coral New question button" do
      get chats_path

      button = response.body[/<button[^>]*>\s*<svg.*?New question/m]
      expect(button).to include("sm-btn--spark")
    end
  end
end
