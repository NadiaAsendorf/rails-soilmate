class CreateHarvests < ActiveRecord::Migration[8.1]
  def change
    create_table :harvests do |t|
      t.references :planting, null: false, foreign_key: true
      t.date :harvested_on
      t.integer :weight_g
      t.string :note

      t.timestamps
    end
  end
end
