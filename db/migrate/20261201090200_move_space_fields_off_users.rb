class MoveSpaceFieldsOffUsers < ActiveRecord::Migration[8.1]
  def change
    remove_column :users, :city, :string
    remove_column :users, :latitude, :float
    remove_column :users, :longitude, :float
    remove_column :users, :space_kind, :string
    remove_column :users, :space_area_m2, :integer
    remove_column :users, :sun_hours_per_day, :integer
    remove_column :users, :orientation, :string

    add_column :users, :household_adults, :integer
    add_column :users, :household_kids, :integer
    change_column :users, :food_preferences, :text
  end
end
