class CreateSpaces < ActiveRecord::Migration[8.1]
  def change
    create_table :spaces do |t|
      t.references :user, null: false, foreign_key: true
      t.string :name
      t.string :kind
      t.decimal :area_m2, precision: 6, scale: 2
      t.decimal :sun_hours_per_day, precision: 3, scale: 1
      t.string :orientation
      t.string :city
      t.float :latitude
      t.float :longitude

      t.timestamps
    end
  end
end
