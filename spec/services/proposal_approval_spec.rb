require "rails_helper"

RSpec.describe ProposalApproval do
  let(:space) { create(:space, area_m2: 6) }
  let(:chat) { create(:chat, user: space.user, kind: "planning", space: space) }
  let(:tomato) { create(:crop, name: "Tomato") }
  let(:basil) { create(:crop, name: "Basil") }
  let(:message) do
    create(:message, chat: chat, role: "assistant", content: "Here you go!", proposal: {
             "title" => "Sunny herbs", "summary" => "Tomato and basil.",
             "crops" => [{ "crop_id" => tomato.id, "name" => "Tomato", "area_m2" => 4.0 },
                         { "crop_id" => basil.id, "name" => "Basil", "area_m2" => 2.0 }]
           })
  end

  subject(:plan) { described_class.new(message).call }

  it "creates the plan exactly as proposed" do
    expect(plan).to be_persisted
    expect(plan).to have_attributes(space: space, title: "Sunny herbs", summary: "Tomato and basil.")
    expect(plan.plantings.map { |planting| [planting.crop, planting.area_m2] }).to eq([[tomato, 4], [basil, 2]])
    expect(plan.tasks).not_to be_empty
  end

  # Proposals made for a space without a size used to have 0 m² crops, which can't be saved
  it "shares the space between the crops when the proposal has no areas" do
    space.update!(area_m2: nil, kind: "balcony")
    message.update!(proposal: message.proposal.merge(
      "crops" => [{ "crop_id" => tomato.id, "name" => "Tomato", "area_m2" => 0.0 },
                  { "crop_id" => basil.id, "name" => "Basil", "area_m2" => 0.0 }]
    ))

    expect(plan).to be_persisted
    expect(plan.plantings.map(&:area_m2)).to all(be_positive)
  end

  it "links the planning chat to the new plan" do
    approved_plan = plan

    expect(chat.reload.plan).to eq(approved_plan)
  end

  it "remembers that this proposal was approved" do
    plan

    expect(message.reload).to be_approved
  end

  # "Change my plan" reopens the chat: a newer proposal updates the same plan (PlanUpdater)
  it "updates the chat's active plan instead of starting a new one" do
    first_plan = plan
    cucumber = create(:crop, name: "Cucumber")
    newer = create(:message, chat: chat, role: "assistant", content: "Added cucumber!", proposal: {
                     "title" => "Sunny herbs and cucumber", "summary" => "Now with cucumber.",
                     "crops" => message.proposal["crops"] + [{ "crop_id" => cucumber.id, "name" => "Cucumber",
                                                               "area_m2" => 1.0 }]
                   })

    updated = described_class.new(newer).call

    expect(updated).to eq(first_plan)
    expect(updated.reload.title).to eq("Sunny herbs and cucumber")
    expect(updated.plantings.map { |planting| planting.crop.name }).to contain_exactly("Tomato", "Basil", "Cucumber")
  end

  it "skips crops that were deleted since the proposal" do
    message.proposal["crops"] << { "crop_id" => 999_999, "name" => "Gone", "area_m2" => 1 }
    message.save!

    expect(plan.plantings.count).to eq(2)
  end

  # A crop the AI added (not in our catalog yet) goes in the database only now, waiting for review
  describe "new crops from the AI" do
    let(:brazil) { create(:region, code: "BR") }
    let(:malabar) do
      { "name" => "Malabar Spinach", "category" => "leafy", "area_m2" => 1.5, "sun_hours_min" => 4,
        "sow_from_month" => 1, "sow_to_month" => 12, "days_to_harvest" => 60, "min_temp_c" => 12,
        "max_temp_c" => 38, "min_depth_cm" => 25, "spacing_cm" => 30, "yield_g_per_m2" => 3000,
        "price_cents_per_kg" => 800, "start_with" => "seeds", "care_tip" => "Give it a trellis.",
        "watch_out" => "Snails.", "ready_sign" => "Big leaves.", "local_tip" => "Grows all year." }
    end

    before do
      space.update!(region: brazil)
      message.proposal["new_crops"] = [malabar]
      message.save!
    end

    it "saves the new crop for review and plants it in the plan" do
      expect { plan }.to change(Crop, :count).by(1)

      new_crop = Crop.find_by!(name: "Malabar Spinach")
      expect(new_crop).to have_attributes(status: "pending", suggested_by: space.user)
      expect(plan.plantings.map { |planting| [planting.crop, planting.area_m2] }).to include([new_crop, 1.5])
    end

    it "still makes the plan when the new crop can't be saved" do
      message.proposal["new_crops"] = [malabar.merge("days_to_harvest" => 5000)]
      message.save!

      expect(plan.plantings.map(&:crop)).to eq([tomato, basil])
    end
  end
end
