require "rails_helper"

# Every page that isn't a tab (Today, My Space, Impact) has a back arrow at the top left
RSpec.describe "Back links", type: :request do
  let(:user) { create(:user) }
  let(:space) { create(:space, user: user, name: "Berlin Balcony") }
  let(:plan) { create(:plan, space: space) }
  let(:planting) { create(:planting, plan: plan, crop: create(:crop, name: "Basil"), variety: nil) }

  before { sign_in user }

  def back_link
    response.body[%r{<a[^>]*class="sm-back"[^>]*>.*?</a>}m]
  end

  def expect_back_to(path, label)
    expect(back_link).to include(%(href="#{path}"), label, "<svg")
  end

  it "goes from a new plan back to My Space" do
    get new_space_plan_path(space)

    expect_back_to(space_path(space), "My Space")
  end

  it "goes from choosing a space for a new plan back to My Space" do
    space
    create(:space, user: user)

    get new_plan_path

    expect_back_to(space_path(space), "My Space")
  end

  it "goes from my plans and from an archived plan back" do
    plan.update!(status: "archived")

    get plans_path
    expect_back_to(space_path(space), "My Space")

    get plan_path(plan)
    expect_back_to(plans_path, "My plans")
  end

  it "goes from my chats back to Today" do
    get chats_path

    expect_back_to(today_path, "Today")
  end

  it "goes from a planning chat back to My Space, and from a crop question back to the crop" do
    planning = create(:chat, user: user, kind: "planning", space: space)
    question = create(:chat, user: user, planting: planting)

    get chat_path(planning)
    expect_back_to(space_path(space), "My Space")

    get chat_path(question)
    expect_back_to(planting_path(planting), "Basil")
  end

  it "goes from a general question back to my chats" do
    get chat_path(create(:chat, user: user))

    expect_back_to(chats_path, "My chats")
  end

  it "goes from the profile back to Today" do
    get profile_path

    expect_back_to(today_path, "Today")
  end

  it "uses the same back arrow on the crop page, forms and the task guide" do
    task = create(:task, plan: plan)

    [planting_path(planting), new_space_path, edit_space_path(space), new_harvest_path, edit_profile_path,
     task_path(task)].each do |path|
      get path
      expect(back_link).to be_present, "no back arrow on #{path}"
    end
  end
end
