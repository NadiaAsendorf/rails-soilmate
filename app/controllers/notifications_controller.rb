# GET /notifications: the page the bell opens. The list itself comes from NotificationFeed.
class NotificationsController < ApplicationController
  def index
    # Only the user's own active plans (PlanPolicy::Scope), so nobody sees someone else's garden
    plans = policy_scope(Plan).active.includes(:space)
    @notifications = NotificationFeed.new(plans).call

    # Remember the previous visit to label what's new on the page, then count everything as seen:
    # the badge on the bell goes away until something new appears.
    @seen_before = current_user.notifications_seen_at
    current_user.update_column(:notifications_seen_at, Time.current) # just a timestamp, no validations needed
    @new_notifications_count = 0
  end
end
