require "rails_helper"

RSpec.describe NotificationsHelper, type: :helper do
  describe "#notification_time" do
    let(:now) { Time.zone.local(2027, 4, 10, 12, 0) }

    it "says Just now for the last minute" do
      expect(helper.notification_time(now - 20.seconds, now: now)).to eq("Just now")
    end

    it "says how long ago, in words" do
      expect(helper.notification_time(now - 3.hours, now: now)).to eq("about 3 hours ago")
      expect(helper.notification_time(now - 2.days, now: now)).to eq("2 days ago")
    end
  end
end
