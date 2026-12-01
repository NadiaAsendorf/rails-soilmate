require "rails_helper"

RSpec.describe AiCropPicker do
  let(:space) { create(:space, name: "Berlin Balcony") }
  let(:tomato) { create(:crop, name: "Tomato") }
  let(:lettuce) { create(:crop, name: "Lettuce") }
  let(:basil) { create(:crop, name: "Basil") }
  let(:candidates) { [tomato, lettuce, basil] }

  # A pretend AI chat that answers with `ai_answer`
  let(:ai_answer) do
    { "crop_names" => ["Tomato", "Basil"], "summary" => "Tomatoes and basil love your sunny balcony." }
  end
  let(:fake_chat) { instance_double(RubyLLM::Chat) }

  before do
    allow(RubyLLM.config).to receive(:openai_api_key).and_return("test-key")
    allow(RubyLLM).to receive(:chat).and_return(fake_chat)
    allow(fake_chat).to receive_messages(with_instructions: fake_chat, with_schema: fake_chat)
    allow(fake_chat).to receive(:ask) { instance_double(RubyLLM::Message, parsed: ai_answer) }
  end

  subject(:choice) { described_class.new(space, candidates).call }

  it "returns the crops the AI chose and its summary" do
    expect(choice[:crops]).to eq([tomato, basil])
    expect(choice[:summary]).to eq("Tomatoes and basil love your sunny balcony.")
  end

  it "tells the AI about the space and the crops it may choose from" do
    choice

    expect(fake_chat).to have_received(:ask).with(a_string_including("Berlin Balcony", "Tomato, Lettuce, Basil"))
  end

  it "matches crop names without caring about upper or lower case" do
    ai_answer["crop_names"] = ["tomato"]

    expect(choice[:crops]).to eq([tomato])
  end

  it "ignores crops the AI made up" do
    ai_answer["crop_names"] = ["Purple Moon Tomato", "Lettuce"]

    expect(choice[:crops]).to eq([lettuce])
  end

  it "never returns more than #{PlanGenerator::MAX_CROPS} crops" do
    ai_answer["crop_names"] = ["Tomato", "Lettuce", "Basil", "Tomato"]
    candidates << create(:crop, name: "Chard")
    ai_answer["crop_names"] << "Chard"

    expect(choice[:crops].size).to eq(PlanGenerator::MAX_CROPS)
  end

  describe "returns nil so the plan falls back to the simple rules" do
    it "when there is no API key, without calling the AI" do
      allow(RubyLLM.config).to receive(:openai_api_key).and_return(nil)

      expect(choice).to be_nil
      expect(RubyLLM).not_to have_received(:chat)
    end

    it "when the AI service fails" do
      allow(fake_chat).to receive(:ask).and_raise(RubyLLM::ServiceUnavailableError)

      expect(choice).to be_nil
    end

    it "when the AI answers with something that is not JSON" do
      allow(fake_chat).to receive(:ask) { instance_double(RubyLLM::Message, parsed: "Grow tomatoes!") }

      expect(choice).to be_nil
    end

    it "when none of the AI's crops are in the list" do
      ai_answer["crop_names"] = ["Pineapple"]

      expect(choice).to be_nil
    end
  end
end
