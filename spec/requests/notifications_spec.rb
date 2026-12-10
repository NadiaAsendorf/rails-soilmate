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

      expect(response.body).to include("is harvest-ready", new_harvest_path(planting_id: planting.id))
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

        expect(bell_with_badge).to include("data-unread", 'aria-label="Notifications: 2 new"')
        expect(bell_with_badge).to match(%r{<span class="sm-topbar__badge"[^>]*>2</span>})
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

        expect(bell_with_badge).to match(%r{<span class="sm-topbar__badge"[^>]*>1</span>})
      end
    end

    # Like the Mac's Notification Center: the bell opens a panel over the page (notification_center_controller.js)
    describe "the notification panel" do
      it "is opened by the bell, and only loads the notifications when it opens" do
        get space_path(space)

        expect(response.body).to include('data-controller="notification-center"',
                                         "click-&gt;notification-center#toggle",
                                         %(data-notification-center-url-value="#{notifications_path}"))
        panel = response.body[%r{<div[^>]*class="sm-notif-center".*?</turbo-frame>}m]
        expect(panel).to include('role="dialog"', 'aria-label="Close notifications"')
        frame_tag = panel[/<turbo-frame[^>]*>/]
        expect(frame_tag).to include('id="notification_center"')
        # No src yet: loading the notifications marks them as seen, so it waits until the panel opens
        expect(frame_tag).not_to include("src=")
      end

      it "shows the same notifications, and a card opens its page in the whole window" do
        create(:task, plan: plan, kind: "weather_alert", title: "Frost tonight")

        get notifications_path

        frame = response.body[%r{<turbo-frame[^>]*id="notification_center".*?</turbo-frame>}m]
        expect(frame).to include('target="_top"', "Frost tonight")
        # Only one frame with this id on the page: the top bar has no panel here
        expect(response.body.scan('id="notification_center"').size).to eq(1)
      end

      it "keeps the bell a normal link to the page, for when JavaScript is off" do
        get space_path(space)

        expect(response.body).to match(/<a (?=[^>]*href="#{notifications_path}")(?=[^>]*sm-topbar__bell)/)
      end

      # Turbo loads links in advance when the mouse is over them (prefetch). For the bell that
      # would mark everything as seen just by hovering, and the panel would stay on "Loading…"
      it "is not loaded in advance when the mouse is over the bell" do
        get space_path(space)

        bell = response.body[/<a[^>]*sm-topbar__bell[^>]*>/]
        expect(bell).to include('data-turbo-prefetch="false"')
      end
    end

    # Every notification on one page, grouped by day like a phone: Today, Yesterday, then the date
    describe "grouped by day" do
      it "puts each notification under the day it appeared, newest day first" do
        create(:task, plan: plan, due_on: Date.today) # today's tasks: today
        create(:task, plan: plan, kind: "care", due_on: Date.yesterday - 1) # missed: shows from yesterday
        create(:harvest, planting: create(:planting, plan: plan), harvested_on: Date.yesterday,
                         created_at: 1.day.ago) # weekly harvest: yesterday

        get notifications_path

        body = response.body
        expect(body).to include(">Today<", ">Yesterday<")
        expect(body.index(">Today<")).to be < body.index(">Yesterday<")
        yesterday = body[%r{<section[^>]*>\s*<div class="sm-notif-day__head">\s*<h2[^>]*>Yesterday<.*?</section>}m]
        expect(yesterday).to include("harvested this week")
      end

      # Urgent ones still come first, but nothing on screen marks them as urgent
      it "shows no urgent count, border or pill" do
        create(:task, plan: plan, kind: "weather_alert")
        create(:planting, plan: plan, expected_harvest_on: Date.today)

        get notifications_path

        expect(response.body).not_to include("urgent")
      end
    end

    # One card per notification: icon, a short label, the time, a bold title and one sentence
    describe "a card" do
      it "links to what to do, with the weather label and the time" do
        alert = create(:task, plan: plan, kind: "weather_alert", title: "Frost tonight")

        get notifications_path

        card = response.body[%r{<a [^>]*class="sm-notif-card sm-notif-card--blue"[^>]*>.*?</a>}m]
        expect(card).to include(%(href="#{task_path(alert)}"), "Frost tonight",
                                "#{space.city} weather", "<time", ">now<")
      end

      # Colour rule: weather blue, ready to pick green, today's care and missed red, impact yellow
      it "colours each card by its kind" do
        create(:task, plan: plan, kind: "weather_alert")
        create(:planting, plan: plan, expected_harvest_on: Date.today)
        create(:task, plan: plan, due_on: Date.today)
        create(:task, plan: plan, kind: "care", due_on: Date.today - 2)
        create(:harvest, planting: create(:planting, plan: plan))

        get notifications_path

        %w[blue green red yellow].each { |tone| expect(response.body).to include("sm-notif-card--#{tone}") }
        expect(response.body.scan("sm-notif-card--red").size).to eq(2) # today's care and missed
      end

      it "has no arrow and no extra buttons, to stay lean" do
        create(:task, plan: plan, kind: "weather_alert")

        get notifications_path

        expect(response.body).not_to include("sm-notif__chevron", "Needs attention", "See what to do</a>")
      end
    end
  end

  # Every card opens the part of the app it talks about, also from the bell's panel
  describe "where each notification goes" do
    before { sign_in user }

    it "opens the panel's links in the whole window, not inside the panel" do
      get space_path(space)

      frame_tag = response.body[/<turbo-frame[^>]*id="notification_center"[^>]*>/]
      expect(frame_tag).to include('target="_top"')
    end

    it "takes missed tasks to Today's Missed card, opened" do
      create(:task, plan: plan, title: "Sow the radishes", due_on: Date.yesterday)

      get notifications_path
      expect(response.body).to include(%(href="#{today_path(open: 'missed', anchor: 'missed')}"))

      get today_path(open: "missed")
      expect(response.body[/<details id="missed"[^>]*>/]).to include("open")
    end

    it "takes today's tasks to Today's task list, and the week's harvest to the recent pickings" do
      create(:task, plan: plan, due_on: Date.today, duration_min: 10)
      create(:harvest, planting: create(:planting, plan: plan), weight_g: 640)

      get notifications_path

      expect(response.body).to include(%(href="#{today_path(anchor: 'todays-tasks')}"),
                                       %(href="#{impact_path(anchor: 'recent-pickings')}"))
    end

    it "has the sections those links jump to" do
      create(:task, plan: plan, due_on: Date.today)
      create(:harvest, planting: create(:planting, plan: plan), weight_g: 640)

      get today_path
      expect(response.body).to include('id="todays-tasks"')

      get impact_path
      expect(response.body).to include('id="recent-pickings"')
    end
  end
end
