require "rails_helper"

# Crops the AI added wait for an admin's review. When an admin (Bruno in the seeds) logs in,
# a dialog lists them with Approve / Reject, and "Later" hides it until the next log in.
RSpec.describe "Crop reviews", type: :request do
  let(:admin) { create(:user, first_name: "Bruno", admin: true) }
  let(:gardener) { create(:user, first_name: "Ana") }
  let(:brazil) { create(:region, code: "BR", name: "Brazil") }
  let!(:crop) do
    create(:crop, :from_ai, name: "Malabar Spinach", suggested_by: gardener).tap do |crop|
      create(:crop_region, crop: crop, region: brazil, sow_from_month: 9, sow_to_month: 11,
                           local_tip: "Sow when the rains start.")
    end
  end

  describe "the review dialog" do
    it "opens for an admin with the crops waiting, who added them, where and how they grow" do
      sign_in admin

      get profile_path

      dialog = response.body[%r{<dialog[^>]*id="crop-review".*?</dialog>}m]
      expect(dialog).to include("Malabar Spinach", "Suggested by Ana", "Brazil (BR)", "Sep–Nov",
                                "Sow when the rains start.", "Approve", "Reject", "Later")
    end

    it "doesn't open for gardeners who aren't admins" do
      sign_in gardener

      get profile_path

      expect(response.body).not_to include('id="crop-review"')
    end

    it "doesn't open when nothing is waiting" do
      crop.update!(status: "approved")
      sign_in admin

      get profile_path

      expect(response.body).not_to include('id="crop-review"')
    end

    it "stays closed after Later, until the next log in" do
      sign_in admin
      post later_crop_reviews_path

      get profile_path

      expect(response.body).not_to include('id="crop-review"')
    end
  end

  # The bell tells admins too: a terracotta "Admin review" notification that opens the dialog again
  describe "the admin notification" do
    it "shows on the notifications page, in terracotta, and counts on the bell" do
      sign_in admin

      get profile_path
      expect(response.body).to match(%r{<span class="sm-topbar__badge"[^>]*>1</span>})

      get notifications_path
      expect(response.body).to include("sm-notif-card sm-notif-card--terracotta", "Admin review",
                                       "1 new crop to check", "Added by the AI: Malabar Spinach.")
    end

    it "opens the review dialog again after Later" do
      sign_in admin
      post later_crop_reviews_path

      get root_path(review_crops: 1)

      expect(response.body).to include('id="crop-review"')
    end

    it "isn't shown to gardeners" do
      sign_in gardener

      get notifications_path

      expect(response.body).not_to include("Admin review")
    end
  end

  describe "approving and rejecting" do
    before { sign_in admin }

    it "approves a crop: now it's offered to everyone in its regions" do
      patch crop_review_path(crop), params: { decision: "approved" }, headers: { "HTTP_REFERER" => profile_url }

      expect(crop.reload).to be_approved
      expect(response).to redirect_to(profile_url)
      expect(flash[:notice]).to eq("Malabar Spinach approved.")
    end

    it "rejects a crop" do
      patch crop_review_path(crop), params: { decision: "rejected" }

      expect(crop.reload).to be_rejected
      expect(flash[:notice]).to eq("Malabar Spinach rejected.")
    end

    it "ignores any other decision" do
      patch crop_review_path(crop), params: { decision: "deleted" }

      expect(crop.reload).to be_pending
    end
  end

  it "doesn't let a gardener who isn't an admin review" do
    sign_in gardener

    patch crop_review_path(crop), params: { decision: "approved" }

    expect(crop.reload).to be_pending
    expect(response).to redirect_to(root_path)
  end
end
