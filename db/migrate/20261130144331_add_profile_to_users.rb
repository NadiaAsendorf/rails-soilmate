class AddProfileToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :first_name, :string
    add_column :users, :city, :string
    add_column :users, :latitude, :float
    add_column :users, :longitude, :float
    add_column :users, :space_kind, :string
    add_column :users, :space_area_m2, :integer
    add_column :users, :sun_hours_per_day, :integer
    add_column :users, :orientation, :string
    add_column :users, :food_preferences, :string
    add_column :users, :weekly_minutes, :integer
    add_column :users, :care_style, :string
  end
end
