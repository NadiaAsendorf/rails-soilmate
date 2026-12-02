require "rails_helper"

# Planning a space by chatting with Soilmate, then approving a proposal.
# The real AI is never called in specs, so Soilmate falls back to its simple rules.
RSpec.describe "Planning chats", type: :request do
  let(:user) { create(:user) }
  let(:space) { create(:space, user: user, name: "Berlin Balcony", sun_hours_per_day: 6.5) }

  # Fits any month, so there is always something to propose
  before { create(:crop, name: "Basil", sun_hours_min: 4, sow_from_month: 1, sow_to_month: 12) }

  before { sign_in user }

  describe "POST /spaces/:space_id/planning_chats" do
    it "starts a planning chat with a first proposal" do
      expect { post space_planning_chats_path(space) }.to change(Chat, :count).by(1)

      chat = Chat.last
      expect(chat).to have_attributes(kind: "planning", space: space, title: "Plan for Berlin Balcony")
      expect(chat.latest_proposal_message.proposal["crops"].first["name"]).to eq("Basil")
      expect(response).to redirect_to(chat_path(chat))
    end

    it "does not plan someone else's space" do
      expect { post space_planning_chats_path(create(:space)) }.not_to change(Chat, :count)
      expect(response).to redirect_to(root_path)
    end
  end

  describe "refining in the chat" do
    it "answers with a new proposal and an approve button" do
      post space_planning_chats_path(space)
      chat = Chat.last

      post chat_messages_path(chat), params: { message: { content: "Only herbs please" } },
                                     headers: { "Accept" => "text/vnd.turbo-stream.html" }

      expect(response.body).to include("Only herbs please", "Approve this plan")
      expect(chat.messages.where.not(proposal: nil).count).to eq(2)
    end

    it "folds the previous proposal away on the page, so only the newest can be approved" do
      post space_planning_chats_path(space)
      chat = Chat.last
      first_proposal = chat.latest_proposal_message

      post chat_messages_path(chat), params: { message: { content: "Only herbs please" } },
                                     headers: { "Accept" => "text/vnd.turbo-stream.html" }

      expect(response.body).to include(%(action="replace" target="message_#{first_proposal.id}"), "Earlier version")
    end

    it "shows one Approve button, on the newest proposal, when the chat is opened" do
      post space_planning_chats_path(space)
      chat = Chat.last
      post chat_messages_path(chat), params: { message: { content: "Only herbs please" } }

      get chat_path(chat)

      expect(response.body.scan("Approve this plan").size).to eq(1)
      expect(response.body).to include("Earlier version")
    end
  end

  describe "POST /messages/:message_id/approval" do
    let(:chat) do
      post space_planning_chats_path(space)
      Chat.last
    end
    let(:proposal_message) { chat.latest_proposal_message }

    it "turns the proposal into a real plan" do
      expect { post message_approval_path(proposal_message) }.to change(Plan, :count).by(1)

      plan = Plan.last
      expect(plan.plantings.map { |planting| planting.crop.name }).to eq(["Basil"])
      expect(chat.reload.plan).to eq(plan)
      expect(response).to redirect_to(plan_path(plan))
    end

    it "does not create a second plan when approving again" do
      post message_approval_path(proposal_message)

      expect { post message_approval_path(proposal_message) }.not_to change(Plan, :count)
      expect(response).to redirect_to(plan_path(chat.reload.plan))
    end

    it "does not let someone else approve it" do
      proposal_message
      sign_in create(:user)

      expect { post message_approval_path(proposal_message) }.not_to change(Plan, :count)
      expect(response).to redirect_to(root_path)
    end
  end
end
