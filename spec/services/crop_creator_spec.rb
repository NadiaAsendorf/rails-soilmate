require "rails_helper"

RSpec.describe CropCreator do
  include ActiveJob::TestHelper

  let(:brazil) { create(:region, code: "BR", name: "Brazil") }
  let(:gardener) { create(:user) }
  let(:space) { create(:space, user: gardener, region: brazil) }

  def suggestion(overrides = {})
    CropSuggestion.new({
      "name" => "Malabar Spinach", "category" => "leafy", "area_m2" => 1.5, "sun_hours_min" => 4,
      "sow_from_month" => 9, "sow_to_month" => 3, "days_to_harvest" => 60, "min_temp_c" => 12,
      "max_temp_c" => 38, "min_depth_cm" => 25, "spacing_cm" => 30, "yield_g_per_m2" => 3000,
      "price_cents_per_kg" => 800, "start_with" => "seeds", "care_tip" => "Give it a trellis.",
      "watch_out" => "Snails love it.", "ready_sign" => "Big glossy leaves.", "local_tip" => "Sow when the rains start."
    }.merge(overrides))
  end

  def create_crop(from = suggestion)
    described_class.new(space).call(from)
  end

  it "saves the new crop, waiting for review, with how it grows in the gardener's region" do
    crop = create_crop

    expect(crop).to be_persisted
    expect(crop).to have_attributes(name: "Malabar Spinach", status: "pending", source: "ai",
                                    suggested_by: gardener, days_to_harvest: 60)
    expect(crop.growing_in(brazil)).to have_attributes(sow_from_month: 9, sow_to_month: 3,
                                                       local_tip: "Sow when the rains start.")
  end

  # The impact maths needs CO₂ and plastic per kg: the average of the catalog crops of the same kind
  it "borrows CO₂ and plastic numbers from catalog crops of the same kind" do
    create(:crop, category: "leafy", co2_g_per_kg: 1000, plastic_g_per_kg: 20)
    create(:crop, category: "leafy", co2_g_per_kg: 2000, plastic_g_per_kg: 40)

    expect(create_crop).to have_attributes(co2_g_per_kg: 1500, plastic_g_per_kg: 30)
  end

  it "asks for an AI photo in the background" do
    expect { create_crop }.to have_enqueued_job(CropPhotoJob)
  end

  it "reuses a crop that already exists with that name, adding this region if it's new there" do
    existing = create(:crop, name: "Malabar Spinach")

    expect { expect(create_crop).to eq(existing) }.not_to change(Crop, :count)
    expect(existing.growing_in(brazil)).to be_present
    expect { create_crop }.not_to change(CropRegion, :count) # already there: nothing new
  end

  it "doesn't bring back a crop an admin rejected" do
    create(:crop, :from_ai, name: "Malabar Spinach", status: "rejected")

    expect(create_crop).to be_nil
  end

  it "does nothing with values out of range, or without a region" do
    expect(create_crop(suggestion("days_to_harvest" => 5000))).to be_nil

    space.update!(region: nil)
    expect(create_crop).to be_nil
  end
end
