require "rails_helper"

RSpec.describe PlanningHelper, type: :helper do
  describe "#approval_confirm_data" do
    let(:space) { create(:space, name: "Terrace Berlin") }
    let(:chat) { create(:chat, user: space.user, kind: "planning", space: space) }
    let(:message) { create(:message, chat: chat, role: "assistant", content: "Here you go!") }

    # The Approve button opens a dialog (confirm_dialog_controller.js) that says what happens next
    it "says plainly that the current plan will be archived, and that harvests are kept" do
      create(:plan, space: space, title: "Spring basics", status: "active")

      data = helper.approval_confirm_data(message)

      expect(data[:confirm_title]).to eq("Start this plan?")
      expect(data[:turbo_confirm]).to include("“Spring basics” will be archived", "Terrace Berlin",
                                              "harvests stay in your Impact")
      expect(data[:confirm_button]).to eq("Yes, start it")
    end

    it "doesn't mention archiving when the space has no active plan" do
      data = helper.approval_confirm_data(message)

      expect(data[:turbo_confirm]).not_to include("archived")
    end

    # "Change my plan": the chat of the running plan updates it instead of archiving it
    it "says the running plan is updated, keeping the growing crops, in its own chat" do
      chat.update!(plan: create(:plan, space: space, title: "Spring basics", status: "active"))

      data = helper.approval_confirm_data(message)

      expect(data[:confirm_title]).to eq("Update your plan?")
      expect(data[:turbo_confirm]).to include("“Spring basics”", "keep growing", "first tasks")
      expect(data[:turbo_confirm]).not_to include("archived")
      expect(data).to include(confirm_button: "Yes, update it", confirm_loading: "Updating your plan…")
    end

    # While the plan is saved, the dialog shows a spinner with this text
    it "has a loading text and leaves the side panel when it's done" do
      expect(helper.approval_confirm_data(message)).to include(confirm_loading: "Planting your plan…",
                                                               turbo_frame: "_top")
    end
  end

  describe "#new_crop_name" do
    it "adds the local name when it is different" do
      expect(helper.new_crop_name("name" => "Malabar Spinach",
                                  "local_name" => "Bertalha")).to eq("Malabar Spinach (Bertalha)")
      expect(helper.new_crop_name("name" => "Jambu", "local_name" => "jambu")).to eq("Jambu")
      expect(helper.new_crop_name("name" => "Jambu")).to eq("Jambu")
    end
  end
end
