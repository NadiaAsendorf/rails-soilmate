require "rails_helper"

# "Got it" on a lesson of a crop's growing guide (the learning path on the crop page)
RSpec.describe "Lessons", type: :request do
  let(:user) { create(:user) }
  let(:crop) { create(:crop, name: "Swiss Chard", how_to_sow: "Sow thinly.", watering: "Keep moist.") }
  let(:planting) { create(:planting, crop: crop, plan: create(:plan, space: create(:space, user: user))) }

  before { sign_in user }

  # Back to the same page: it reloads with Turbo's morph and keeps the scroll position, so nothing jumps
  it "remembers the lesson and goes back to the same page, without jumping" do
    planting.learn!("quantity")

    patch planting_lesson_path(planting, "sow")

    expect(planting.reload.learned_lessons).to eq(%w[quantity sow])
    expect(response).to redirect_to(planting_path(planting))
  end

  it "shows the expert badge (once) when the last lesson is learned" do
    planting.update!(learned_lessons: %w[quantity sow])

    patch planting_lesson_path(planting, "watering")

    expect(response).to redirect_to(planting_path(planting))
    follow_redirect!
    expect(response.body).to include("Swiss chard expert", "sm-learning__badge--new")
    get planting_path(planting)
    expect(response.body).to include("Swiss chard expert")
    expect(response.body).not_to include("sm-learning__badge--new") # the celebration plays once
  end

  it "ignores a lesson that doesn't exist" do
    patch planting_lesson_path(planting, "flying")

    expect(planting.reload.learned_lessons).to eq([])
    expect(response).to redirect_to(planting_path(planting))
  end

  it "doesn't touch someone else's crop" do
    other = create(:planting, crop: crop)

    patch planting_lesson_path(other, "sow")

    expect(other.reload.learned_lessons).to eq([])
    expect(response).to redirect_to(root_path)
  end
end
