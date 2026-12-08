# GET /notifications: the page the bell opens. The list itself comes from NotificationFeed.
class NotificationsController < ApplicationController
  def index
    # Only the user's own active plans (PlanPolicy::Scope), so nobody sees someone else's garden
    plans = policy_scope(Plan).active.includes(:space)
    # Admins also get the crops the AI added that wait for their review
    notifications = NotificationFeed.new(plans, away: current_user.away_dates, admin: current_user.admin?).call

    # Grouped by the day each one appeared, newest day first: [[date, [notifications]], ...]
    # Inside a day, the feed's order is kept (urgent ones first).
    @days = notifications.group_by { |notification| notification[:at].to_date }.sort_by { |date, _| date }.reverse

    # Count everything as seen: the badge on the bell goes away until something new appears
    current_user.update_column(:notifications_seen_at, Time.current) # just a timestamp, no validations needed
    @new_notifications_count = 0
  end
end
