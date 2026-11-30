class CreatePlantings < ActiveRecord::Migration[8.1]
  def change
    create_table :plantings do |t|
      t.references :plan, null: false, foreign_key: true
      t.references :crop, null: false, foreign_key: true
      t.string :variety
      t.string :container
      t.integer :area_m2
      t.date :planted_on
      t.date :expected_harvest_on
      t.string :stage

      t.timestamps
    end
  end
end
