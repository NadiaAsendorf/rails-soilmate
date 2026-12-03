require "rails_helper"

RSpec.describe "Today", type: :request do
  let(:user) { create(:user) }
  let(:plan) { create(:plan, space: create(:space, user: user)) }

  before { sign_in user }

  it "reminds me to log a harvest for crops that are ready to pick" do
    ready = create(:planting, plan: plan, crop: create(:crop, name: "Basil"), stage: "harvesting")
    create(:planting, plan: plan, crop: create(:crop, name: "Kale"), stage: "growing")

    get root_path

    expect(response.body).to include("Ready to pick", "Basil")
    harvest_link = Regexp.escape(new_harvest_path(planting_id: ready.id))
    expect(response.body).to match(/<a (?=[^>]*sm-btn--pop)(?=[^>]*href="#{harvest_link}")/)
  end

  it "doesn't show the reminder when nothing is ready" do
    create(:planting, plan: plan, stage: "growing")

    get root_path

    expect(response.body).not_to include("Ready to pick")
  end

  # The guide opens right in the task card (like "How are these estimated?"), no extra page needed
  it "shows each task's step-by-step guide in an expandable section" do
    task = create(:task, plan: plan, title: "Water the basil", due_on: Date.today)
    create(:guide_step, task: task, position: 2, title: "Water slowly at the base", body: "Until it drips out.")
    create(:guide_step, task: task, position: 1, title: "Feel the soil", body: "Push a finger in 2 cm.",
                        callout_kind: "tip", callout_text: "Morning is best")

    get root_path

    expect(response.body).to include("<details", "Step-by-step guide", "2 steps")
    expect(response.body.index("Feel the soil")).to be < response.body.index("Water slowly at the base")
    expect(response.body).to include("Push a finger in 2 cm.", "Morning is best")
  end

  it "has no guide section for a task without steps" do
    create(:task, plan: plan, title: "Water the basil", due_on: Date.today)

    get root_path

    expect(response.body).not_to include("Step-by-step guide")
  end
end
