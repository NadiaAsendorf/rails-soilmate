require "rails_helper"

# The JSON a planning proposal is saved as (messages.proposal)
RSpec.describe PlanProposal do
  it "lists catalog crops by id, name and area" do
    tomato = create(:crop, name: "Tomato")

    proposal = described_class.build(title: "Sunny", summary: "Tomatoes.", plantings: [{ crop: tomato, area_m2: 4 }])

    expect(proposal).to eq("title" => "Sunny", "summary" => "Tomatoes.",
                           "crops" => [{ "crop_id" => tomato.id, "name" => "Tomato", "area_m2" => 4.0 }])
  end

  it "keeps new crops from the AI apart, with all their values" do
    suggestion = CropSuggestion.new("name" => "Jambu", "days_to_harvest" => 50)

    proposal = described_class.build(title: "T", summary: "S", plantings: [{ crop: suggestion, area_m2: 1 }])

    expect(proposal["crops"]).to eq([])
    expect(proposal["new_crops"]).to eq([{ "name" => "Jambu", "days_to_harvest" => 50, "area_m2" => 1.0 }])
  end
end
