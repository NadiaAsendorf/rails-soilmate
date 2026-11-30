class CreateCrops < ActiveRecord::Migration[8.1]
  def change
    create_table :crops do |t|
      t.string :name
      t.string :category
      t.integer :sun_hours_min
      t.integer :sow_from_month
      t.integer :sow_to_month
      t.integer :days_to_harvest
      t.integer :min_temp_c
      t.integer :max_temp_c
      t.integer :yield_g_per_m2
      t.integer :price_cents_per_kg
      t.integer :co2_g_per_kg

      t.timestamps
    end
  end
end
