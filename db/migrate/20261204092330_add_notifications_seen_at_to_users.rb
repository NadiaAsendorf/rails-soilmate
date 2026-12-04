# When the user last opened the notifications page. The bell counts the notifications
# that appeared after it (NotificationFeed#new_count). Empty until the first visit.
class AddNotificationsSeenAtToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :notifications_seen_at, :datetime
  end
end
