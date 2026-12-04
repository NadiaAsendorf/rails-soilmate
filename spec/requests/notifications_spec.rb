require "rails_helper"

# The notifications page (/notifications) and the bell in the top bar that opens it
RSpec.describe "Notifications", type: :request do
  let(:user) { create(:user) }
  let(:space) { create(:space, user: user) }
  let(:plan) { create(:plan, space: space) }

  it "sends visitors to the login page" do
    get notifications_path

    expect(response).to redirect_to(new_user_session_path)
  end

  context "when logged in" do
    before { sign_in user }

    it "says when there is nothing new" do
      get notifications_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("You're all caught up")
    end

    it "shows a weather alert with a link to what to do" do
      alert = create(:task, plan: plan, kind: "weather_alert", title: "Frost tonight")

      get notifications_path

      expect(response.body).to include("Frost tonight", task_path(alert))
    end

    it "shows a crop that is ready to pick, with a link to log the harvest" do
      planting = create(:planting, plan: plan, expected_harvest_on: Date.today)

      get notifications_path

      expect(response.body).to include("ready to pick", new_harvest_path(planting_id: planting.id))
    end

    it "shows today's tasks and the week's harvest" do
      create(:task, plan: plan, due_on: Date.today, duration_min: 10)
      create(:harvest, planting: create(:planting, plan: plan), weight_g: 640)

      get notifications_path

      expect(response.body).to include("1 care task today", "640 g", impact_path)
    end

    it "only shows my own notifications" do
      create(:task, kind: "weather_alert", title: "Someone else's frost")

      get notifications_path

      expect(response.body).not_to include("Someone else's frost")
    end

    describe "the bell in the top bar" do
      # The bell is in the top bar of every signed-in screen, e.g. My Space
      def bell
        get space_path(space)
        response.body[/<a[^>]*sm-topbar__bell[^>]*>/]
      end

      it "opens the notifications page" do
        expect(bell).to include(%(href="#{notifications_path}"))
      end

      # The full bell link, with the badge inside it
      def bell_with_badge
        get space_path(space)
        response.body[%r{<a[^>]*sm-topbar__bell.*?</a>}m]
      end

      it "shows how many notifications are new" do
        create(:task, plan: plan, kind: "weather_alert")
        create(:task, plan: plan, due_on: Date.today)

        expect(bell_with_badge).to include("data-unread", 'aria-label="Notifications: 2 new"',
                                           %(<span class="sm-topbar__badge" aria-hidden="true">2</span>))
      end

      it "has no badge when there is nothing at all" do
        expect(bell_with_badge).not_to include("data-unread", "sm-topbar__badge")
      end

      it "clears the badge once the notifications page was opened" do
        create(:task, plan: plan, kind: "weather_alert")
        get notifications_path

        expect(bell_with_badge).not_to include("sm-topbar__badge")
      end

      it "shows the badge again when something new appears after the visit" do
        user.update!(notifications_seen_at: 1.minute.ago)
        create(:task, plan: plan, kind: "weather_alert") # created after the visit

        expect(bell_with_badge).to include(%(<span class="sm-topbar__badge" aria-hidden="true">1</span>))
      end
    end

    describe "the New label on the page" do
      it "labels what appeared since the last visit, but not what was already seen" do
        create(:task, plan: plan, due_on: Date.today) # today's tasks: at the start of today
        user.update!(notifications_seen_at: Date.today.beginning_of_day + 1.minute)
        create(:task, plan: plan, kind: "weather_alert", title: "Frost tonight") # new since the visit

        get notifications_path

        frost_card = response.body[%r{<article[^>]*>(?:(?!</article>).)*Frost tonight.*?</article>}m]
        today_card = response.body[%r{<article[^>]*>(?:(?!</article>).)*care task today.*?</article>}m]
        expect(frost_card).to include(">New<")
        expect(today_card).not_to include(">New<")
      end
    end

    # Balanced card: icon on the left, text in the middle, time and New on the right,
    # the urgent label bottom left and the action button bottom right
    describe "the card layout" do
      it "puts the time and New top right, and the action button bottom right" do
        create(:task, plan: plan, kind: "weather_alert", title: "Frost tonight")

        get notifications_path

        card = response.body[%r{<article[^>]*>(?:(?!</article>).)*Frost tonight.*?</article>}m]
        meta = card[%r{<div class="sm-notification__meta">.*?</div>}m]
        foot = card[%r{<div class="sm-notification__foot">.*?</div>}m]
        expect(meta).to include("<time", "Just now", ">New<")
        expect(foot).to include("Needs attention", "See what to do")
      end
    end
  end
end
