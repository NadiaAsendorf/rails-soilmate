# Away mode: the gardener is travelling from away_from to away_until (both days included).
# Tasks in those days are paused, with a "get ready" task before and a "welcome back" check after.
class AddAwayDatesToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :away_from, :date
    add_column :users, :away_until, :date
  end
end
