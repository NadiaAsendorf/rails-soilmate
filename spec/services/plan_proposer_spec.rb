require "rails_helper"

RSpec.describe PlanProposer do
  let(:april) { Date.new(2027, 4, 10) }
  let(:user) { create(:user, food_preferences: "") }
  let(:space) { create(:space, user: user, name: "Berlin Balcony", area_m2: 6, sun_hours_per_day: 6.5) }
  let(:chat) { create(:chat, user: user, kind: "planning", space: space, title: "Plan for Berlin Balcony") }

  # Both fit the space in April
  let!(:tomato) { create(:crop, name: "Tomato", sun_hours_min: 6, sow_from_month: 3, sow_to_month: 5) }
  let!(:lettuce) { create(:crop, name: "Lettuce", sun_hours_min: 4, sow_from_month: 3, sow_to_month: 9) }

  # A pretend AI chat that answers with `ai_answer`
  let(:ai_answer) do
    {
      "reply" => "Here is a sunny salad plan! Shall I change anything?",
      "title" => "Salad balcony",
      "summary" => "Tomatoes and lettuce for summer salads.",
      "crops" => [{ "name" => "Tomato", "area_m2" => 4 }, { "name" => "Lettuce", "area_m2" => 2 }]
    }
  end
  let(:fake_chat) { instance_double(RubyLLM::Chat) }

  before do
    allow(RubyLLM.config).to receive(:openai_api_key).and_return("test-key")
    allow(RubyLLM).to receive(:chat).and_return(fake_chat)
    allow(fake_chat).to receive_messages(with_instructions: fake_chat, with_schema: fake_chat)
    allow(fake_chat).to receive(:add_message)
    allow(fake_chat).to receive(:ask) { instance_double(RubyLLM::Message, parsed: ai_answer) }
  end

  def propose(text = nil)
    described_class.new(chat, today: april).call(text)
  end

  describe "the first proposal" do
    it "saves Soilmate's reply with the proposed plan as JSON" do
      question, answer = propose

      expect(question).to be_nil
      expect(answer).to be_persisted
      expect(answer.content).to eq("Here is a sunny salad plan! Shall I change anything?")
      expect(answer.proposal).to eq(
        "title" => "Salad balcony",
        "summary" => "Tomatoes and lettuce for summer salads.",
        "crops" => [
          { "crop_id" => tomato.id, "name" => "Tomato", "area_m2" => 4.0 },
          { "crop_id" => lettuce.id, "name" => "Lettuce", "area_m2" => 2.0 }
        ]
      )
    end

    it "tells the AI about the gardener and the crops that fit" do
      propose

      expect(fake_chat).to have_received(:with_instructions)
        .with(a_string_including("Berlin Balcony", "Tomato", "Lettuce", "6 m²"))
    end
  end

  describe "refining the plan" do
    it "saves the gardener's message and sends the conversation so far" do
      first_question, first_answer = propose
      expect(first_question).to be_nil

      question, = propose("No tomatoes please, more salad")

      expect(question).to have_attributes(role: "user", content: "No tomatoes please, more salad")
      expect(fake_chat).to have_received(:add_message)
        .with(role: :assistant, content: a_string_including(first_answer.content, "Tomato 4.0 m²"))
      expect(fake_chat).to have_received(:ask).with("No tomatoes please, more salad")
    end
  end

  # "Change my plan" reopens the chat of the running plan
  describe "changing the plan that is growing" do
    let(:plan) { create(:plan, space: space, status: "active") }
    # Sown last month, can't be sown in April any more
    let(:pea_shoots) { create(:crop, name: "Pea Shoots", sun_hours_min: 2, sow_from_month: 1, sow_to_month: 3) }

    before do
      create(:planting, plan: plan, crop: pea_shoots, area_m2: 0.25, stage: "seedling", stage_chosen: true)
      create(:planting, plan: plan, crop: lettuce, area_m2: 2, stage: "growing", stage_chosen: true)
    end

    it "tells the AI which crops are already growing" do
      propose("Add another crop please")

      expect(fake_chat).to have_received(:with_instructions)
        .with(a_string_including("growing now: Pea Shoots (0.25 m², seedling), Lettuce (2.0 m², growing)"))
    end

    it "keeps a growing crop that is out of season now" do
      ai_answer["crops"] = [{ "name" => "Pea Shoots", "area_m2" => 0.25 }, { "name" => "Lettuce", "area_m2" => 2 },
                            { "name" => "Tomato", "area_m2" => 2 }]

      _, answer = propose("Add tomatoes please")

      expect(answer.proposal["crops"].map { |crop| crop["name"] }).to eq(["Pea Shoots", "Lettuce", "Tomato"])
    end

    # A full plan (5 crops) must still be able to grow: up to 3 more than what's already growing
    it "lets the AI add crops to a plan that already has 5" do
      %w[Basil Chives Mint].each do |name|
        herb = create(:crop, name: name, sun_hours_min: 2, sow_from_month: 1, sow_to_month: 12)
        create(:planting, plan: plan, crop: herb, area_m2: 0.5)
      end
      growing = ["Pea Shoots", "Lettuce", "Basil", "Chives", "Mint"].map { |name| { "name" => name, "area_m2" => 0.5 } }
      ai_answer["crops"] = [*growing, { "name" => "Tomato", "area_m2" => 1 }]

      _, answer = propose("Add one more crop please")

      expect(fake_chat).to have_received(:with_instructions).with(a_string_including("Choose 1 to 8 crops"))
      expect(answer.proposal["crops"].size).to eq(6)
    end

    # The AI said "I added strawberries" but they can't go in now: the reply must not claim it
    it "says which crops the AI named can't go in now, and why" do
      create(:crop, name: "Strawberries", sun_hours_min: 4, sow_from_month: 6, sow_to_month: 8)
      ai_answer["reply"] = "I added strawberries!"
      ai_answer["crops"] = [{ "name" => "Lettuce", "area_m2" => 2 }, { "name" => "Strawberries", "area_m2" => 1 }]

      _, answer = propose("Add strawberries")

      expect(answer.proposal["crops"].map { |crop| crop["name"] }).to eq(["Lettuce"])
      expect(answer.content).to include("I added strawberries!",
                                        "Strawberries (plant Jun–Aug) can't go in the plan right now.")
    end

    it "keeps the plan as it is when the AI can't answer, instead of starting over" do
      chat.update!(plan: plan) # approved in this chat
      pea_shoots_only = [{ "crop_id" => pea_shoots.id, "name" => "Pea Shoots", "area_m2" => 0.25 }]
      create(:message, chat: chat, role: "assistant", content: "Here's your plan", approved_at: Time.current,
                       proposal: { "title" => "Mine", "summary" => "", "crops" => pea_shoots_only })
      allow(fake_chat).to receive(:ask).and_raise(RubyLLM::ServiceUnavailableError)

      _, answer = propose("Add another crop please")

      expect(answer.proposal).to be_nil # the approved proposal above stays the newest one
      expect(answer.content).to include("couldn't change your plan", "crop picker")
    end
  end

  describe "keeping the proposal realistic" do
    it "ignores crops that don't fit the space or that the AI made up" do
      create(:crop, name: "Pepper", sun_hours_min: 8, sow_from_month: 3, sow_to_month: 5)
      ai_answer["crops"] = [{ "name" => "Pepper", "area_m2" => 2 }, { "name" => "Moon Melon", "area_m2" => 2 },
                            { "name" => "lettuce", "area_m2" => 2 }]

      _, answer = propose

      expect(answer.proposal["crops"].map { |crop| crop["name"] }).to eq(["Lettuce"])
    end

    it "shares the area evenly when the AI's areas don't fit the space" do
      ai_answer["crops"] = [{ "name" => "Tomato", "area_m2" => 10 }, { "name" => "Lettuce", "area_m2" => 5 }]

      _, answer = propose

      expect(answer.proposal["crops"].map { |crop| crop["area_m2"] }).to eq([3.0, 3.0])
    end
  end

  describe "without an AI answer" do
    before { allow(fake_chat).to receive(:ask).and_raise(RubyLLM::ServiceUnavailableError) }

    it "still proposes a simple plan based on the rules" do
      _, answer = propose

      expect(answer.proposal["crops"].map { |crop| crop["name"] }).to eq(%w[Lettuce Tomato])
      expect(answer.content).to include("simple rules")
    end

    # The size is optional: without it the crops still get room, never 0 m²
    it "gives every crop some room when the space has no size" do
      space.update!(area_m2: nil)

      _, answer = propose

      expect(answer.proposal["crops"].map { |crop| crop["area_m2"] }).to all(be_positive)
    end
  end

  it "explains when no crop fits the space right now" do
    space.update!(sun_hours_per_day: 1)

    _, answer = propose

    expect(answer).not_to be_proposal
    expect(answer.content).to include("No crops fit this space right now")
  end

  describe "food the gardener likes" do
    before do
      user.update!(food_preferences: "strawberries")
      create(:crop, name: "Strawberries", sun_hours_min: 5, sow_from_month: 6, sow_to_month: 8)
    end

    it "tells the AI which liked crops can't be planted now, and why" do
      propose

      expect(fake_chat).to have_received(:with_instructions).with(a_string_including("Strawberries (plant Jun–Aug)"))
    end

    it "says so in the rule-based reply too" do
      allow(fake_chat).to receive(:ask).and_raise(RubyLLM::ServiceUnavailableError)

      _, answer = propose

      expect(answer.content).to include("You like strawberries", "plant Jun–Aug")
    end
  end

  # The crop picker sends the crops the gardener ticked
  describe "planning with picked crops" do
    it "asks for exactly those crops" do
      question, = described_class.new(chat, today: april).call(nil, crop_ids: [lettuce.id])

      expect(question.content).to eq("Please make my plan with: Lettuce.")
    end

    it "uses them in the rule-based plan" do
      allow(fake_chat).to receive(:ask).and_raise(RubyLLM::ServiceUnavailableError)

      _, answer = described_class.new(chat, today: april).call(nil, crop_ids: [lettuce.id])

      expect(answer.proposal["crops"].map { |crop| crop["name"] }).to eq(["Lettuce"])
    end
  end

  # "What do I need to buy?" is a question, not a new plan
  it "answers a question without replacing the plan" do
    propose
    ai_answer.merge!("new_plan" => false, "reply" => "You need 1 packet of lettuce seeds.")

    _, answer = propose("What do I need to buy?")

    expect(answer).not_to be_proposal
    expect(answer.content).to eq("You need 1 packet of lettuce seeds.")
    expect(fake_chat).to have_received(:with_instructions).with(a_string_including("Shopping list")).at_least(:once)
  end

  # The AI may add crops people grow in the gardener's country that aren't in our catalog yet.
  # They stay in the proposal JSON until the plan is approved (then CropCreator saves them).
  describe "new crops from the AI" do
    let(:brazil) { create(:region, code: "BR", name: "Brazil") }
    let(:malabar) do
      { "name" => "Malabar Spinach", "local_name" => "Bertalha", "category" => "leafy", "area_m2" => 1.5,
        "sun_hours_min" => 4, "sow_from_month" => 1, "sow_to_month" => 12, "days_to_harvest" => 60,
        "min_temp_c" => 12, "max_temp_c" => 38, "min_depth_cm" => 25, "spacing_cm" => 30,
        "yield_g_per_m2" => 3000, "price_cents_per_kg" => 800, "start_with" => "seeds",
        "care_tip" => "Give it a trellis.", "watch_out" => "Snails.", "ready_sign" => "Big leaves.",
        "local_tip" => "Grows all year in the warmth." }
    end

    before do
      space.update!(region: brazil)
      ai_answer.merge!("crops" => [{ "name" => "Tomato", "area_m2" => 4 }], "new_crops" => [malabar])
    end

    it "keeps them in the proposal, next to the catalog crops" do
      _, answer = propose

      expect(answer.proposal["crops"]).to eq([{ "crop_id" => tomato.id, "name" => "Tomato", "area_m2" => 4.0 }])
      expect(answer.proposal["new_crops"]).to contain_exactly(
        a_hash_including("name" => "Malabar Spinach", "local_name" => "Bertalha", "area_m2" => 1.5)
      )
    end

    it "tells the AI the country, and which crops already exist so it doesn't add them twice" do
      propose

      expect(fake_chat).to have_received(:with_instructions)
        .with(a_string_including("Country: Brazil (BR)", "new_crops", "Tomato", "Lettuce"))
    end

    it "drops a new crop with made-up numbers" do
      ai_answer["new_crops"] = [malabar.merge("days_to_harvest" => 5000)]

      _, answer = propose

      expect(answer.proposal).not_to have_key("new_crops")
    end

    it "uses the catalog crop when the 'new' crop is one we already have" do
      ai_answer["new_crops"] = [malabar.merge("name" => "lettuce")]

      _, answer = propose

      expect(answer.proposal["crops"].map { |crop| crop["name"] }).to eq(%w[Tomato Lettuce])
      expect(answer.proposal).not_to have_key("new_crops")
    end

    it "adds at most 2 new crops" do
      ai_answer["new_crops"] = %w[Jambu Taioba Ora-pro-nobis].map do |name|
        malabar.merge("name" => name, "area_m2" => 0.5)
      end

      _, answer = propose

      expect(answer.proposal["new_crops"].size).to eq(2)
    end

    it "adds none when the space's country is unknown" do
      space.update!(region: nil)

      _, answer = propose

      expect(answer.proposal).not_to have_key("new_crops")
    end
  end
end
