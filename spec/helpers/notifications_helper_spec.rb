require "rails_helper"

RSpec.describe NotificationsHelper, type: :helper do
  let(:now) { Time.zone.local(2027, 4, 10, 12, 0) }

  # Today: how long ago ("15m ago"); earlier days (already under their day heading): the clock time
  describe "#notification_time" do
    it "says now for the last minute" do
      expect(helper.notification_time(now - 20.seconds, now: now)).to eq("now")
    end

    it "says how long ago for today" do
      expect(helper.notification_time(now - 15.minutes, now: now)).to eq("15m ago")
      expect(helper.notification_time(now - 2.hours, now: now)).to eq("2h ago")
    end

    it "shows the clock time for earlier days" do
      expect(helper.notification_time(Time.zone.local(2027, 4, 9, 18, 30), now: now)).to eq("18:30")
    end
  end

  describe "#notification_day_heading" do
    let(:today) { Date.new(2027, 4, 10) }

    it "says Today and Yesterday, then the date" do
      expect(helper.notification_day_heading(today, today: today)).to eq("Today")
      expect(helper.notification_day_heading(today - 1, today: today)).to eq("Yesterday")
      expect(helper.notification_day_heading(Date.new(2027, 4, 5), today: today)).to eq("Mon 5 Apr")
    end
  end

  # The colour rule: one fixed colour per kind of notification (NotificationsHelper::TONES)
  describe "colours" do
    it "gives each kind its colour" do
      expect(helper.notification_tone(:weather_alert)).to eq(:blue)
      expect(helper.notification_tone(:ready_to_harvest)).to eq(:green)
      expect(helper.notification_tone(:todays_tasks)).to eq(:red)
      expect(helper.notification_tone(:missed_tasks)).to eq(:red)
      expect(helper.notification_tone(:weekly_harvest)).to eq(:yellow)
      expect(helper.notification_tone(:crops_to_review)).to eq(:terracotta) # admin only, like the review dialog
    end

    it "has a colour for every kind the feed can send" do
      kinds = %i[weather_alert missed_tasks ready_to_harvest todays_tasks weekly_harvest crops_to_review]

      expect(NotificationsHelper::TONES.keys).to match_array(kinds)
    end
  end

  # A short category label above each title
  describe "labels" do
    it "names the city for a weather alert" do
      space = create(:space, city: "Lisbon, Portugal")
      task = create(:task, plan: create(:plan, space: space), kind: "weather_alert")

      expect(helper.notification_content(kind: :weather_alert, task: task)[:label]).to eq("Lisbon weather")
    end

    it "has a label for every other kind" do
      expect(helper.notification_content(kind: :missed_tasks, count: 2)[:label]).to eq("Missed")
      expect(helper.notification_content(kind: :todays_tasks, count: 1, minutes: 5)[:label]).to eq("Today's care")
      expect(helper.notification_content(kind: :weekly_harvest, weight_g: 100, co2_saved_g: 0)[:label])
        .to eq("Your impact")
    end
  end

  # Admins: the crops the AI added, waiting for review. Opens the review dialog again, even after "Later".
  describe "crops to review (admins)" do
    it "names the crops and opens the review dialog" do
      content = helper.notification_content(kind: :crops_to_review, names: ["Malabar Spinach", "Kohlrabi"])

      expect(content).to include(label: "Admin review", title: "2 new crops to check",
                                 body: "Added by the AI: Malabar Spinach and Kohlrabi.",
                                 path: root_path(review_crops: 1))
    end
  end
end
