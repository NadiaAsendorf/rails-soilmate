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

    # Change my plan for a plan made without a chat (a quick plan, the demo plans): always a chat, never the form
    it "starts a chat to change a plan that has none, which approving will update" do
      plan = create(:plan, space: space, title: "Winter windowsill", status: "active")
      create(:planting, plan: plan, crop: Crop.find_by(name: "Basil"))

      expect { post space_planning_chats_path(space, plan_id: plan.id) }.to change(Chat, :count).by(1)

      chat = Chat.last
      expect(chat).to have_attributes(kind: "planning", space: space, plan: plan)
      expect(chat.messages.last).to have_attributes(role: "assistant", proposal: nil)
      expect(chat.messages.last.content).to include("Winter windowsill", "Basil", "What would you like to change?")
      expect(response).to redirect_to(chat_path(chat))

      expect { post space_planning_chats_path(space, plan_id: plan.id) }.not_to change(Chat, :count)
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

  # A crop the AI added (not in our catalog yet) is shown with its local name and a "New" mark
  it "shows the new crops of a proposal, marked as new" do
    post space_planning_chats_path(space)
    message = Chat.last.latest_proposal_message
    message.proposal["new_crops"] = [{ "name" => "Malabar Spinach", "local_name" => "Bertalha", "area_m2" => 1.5 }]
    message.save!

    get chat_path(Chat.last)

    expect(response.body).to include("Malabar Spinach (Bertalha) · 1.5 m²", "New")
  end

  # The Approve button opens the Forest Glass dialog (confirm_dialog_controller.js), not the browser's grey box
  it "asks before approving with a dialog that explains what happens" do
    post space_planning_chats_path(space)

    get chat_path(Chat.last)

    expect(response.body).to include('data-confirm-title="Start this plan?"', "data-confirm-loading=")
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
      expect(response).to redirect_to(today_path) # the first tasks are waiting on Today
    end

    it "does not create a second plan when approving again" do
      post message_approval_path(proposal_message)

      expect { post message_approval_path(proposal_message) }.not_to change(Plan, :count)
      expect(response).to redirect_to(today_path)
    end

    # "Change my plan" reopens this chat: a newer proposal can be approved and updates the same plan
    it "saves a changed plan, so the new crop shows on My Space" do
      post message_approval_path(proposal_message)
      plan = chat.reload.plan
      create(:crop, name: "Mint", sun_hours_min: 4, sow_from_month: 1, sow_to_month: 12)
      post chat_messages_path(chat), params: { crop_ids: Crop.where(name: %w[Basil Mint]).ids },
                                     headers: { "Accept" => "text/vnd.turbo-stream.html" }

      get chat_path(chat)
      expect(response.body).to include("Approve this plan", 'data-confirm-title="Update your plan?"')

      expect { post message_approval_path(chat.latest_proposal_message) }.not_to change(Plan, :count)
      expect(response).to redirect_to(space_path(space))
      expect(plan.reload.plantings.map { |planting| planting.crop.name }).to contain_exactly("Basil", "Mint")

      get space_path(space)
      expect(response.body).to include("Mint")
    end

    it "shows the approved proposal as approved, without the button" do
      post message_approval_path(proposal_message)

      get chat_path(chat)

      expect(response.body).to include("See your approved plan")
      expect(response.body).not_to include("Approve this plan")
    end

    # Deleting a plan lives in its chat (not on My Space), next to the button that saves it
    it "offers Delete plan next to the approved plan's button" do
      post message_approval_path(proposal_message)

      get chat_path(chat)

      actions = response.body[%r{<div class="sm-form-actions">.*?</form>\s*</div>}m]
      expect(actions).to include("See your approved plan", plan_path(chat.reload.plan), "Delete plan",
                                 'data-turbo-confirm="Delete this plan and all its tasks?"')
    end

    it "has no Delete plan before the plan is approved" do
      get chat_path(chat)

      expect(response.body).to include("Approve this plan")
      expect(response.body).not_to include("Delete plan")
    end

    it "does not let someone else approve it" do
      proposal_message
      sign_in create(:user)

      expect { post message_approval_path(proposal_message) }.not_to change(Plan, :count)
      expect(response).to redirect_to(root_path)
    end
  end

  # Every "Make a plan" button posts here, so it must not pile up empty chats
  it "reopens the space's unfinished planning chat instead of starting another" do
    post space_planning_chats_path(space)
    chat = Chat.last

    expect { post space_planning_chats_path(space) }.not_to change(Chat, :count)
    expect(response).to redirect_to(chat_path(chat))
  end

  describe "the crop picker" do
    before { user.update!(food_preferences: "tomatoes") }

    it "shows the whole catalog by group, with why a crop doesn't fit now" do
      create(:crop, name: "Cherry Tomato", sun_hours_min: 4, sow_from_month: 2, sow_to_month: 2)
      post space_planning_chats_path(space)

      get chat_path(Chat.last)

      body = response.body
      expect(body).to include("Pick your crops", "Herbs", "Tomatoes, peppers &amp; co", "plant Feb–Feb")
      expect(body).to match(/<input[^>]*type="checkbox"[^>]*disabled/) # the tomato can't be ticked now
    end

    it "plans with the ticked crops" do
      post space_planning_chats_path(space)
      chat = Chat.last
      basil = Crop.find_by(name: "Basil")

      post chat_messages_path(chat), params: { crop_ids: [basil.id] },
                                     headers: { "Accept" => "text/vnd.turbo-stream.html" }

      expect(response.body).to include("Please make my plan with: Basil.")
      expect(chat.latest_proposal_message.proposal["crops"].map { |crop| crop["name"] }).to eq(["Basil"])
    end
  end

  # After approving, My Space has the shopping list for the new plan
  it "shows the shopping list on My Space once the plan is approved" do
    post space_planning_chats_path(space)
    post message_approval_path(Chat.last.latest_proposal_message)

    get space_path(space)

    expect(response.body).to include("Shopping list", "Basil", "of seeds", "Watering can")
  end

  # The shopping list's header is always in sight in the space's card (not inside its header),
  # and opens with a down arrow, closes with an up arrow
  it "keeps the shopping list's header visible in the space's card" do
    post space_planning_chats_path(space)
    post message_approval_path(Chat.last.latest_proposal_message)

    get space_path(space)

    head = response.body[%r{<summary class="sm-expand__summary sm-space-head".*?</summary>}m]
    expect(head).not_to include("Shopping list")
    expect(response.body).to include('<details class="sm-fold sm-space-card__shopping">')
  end
end
