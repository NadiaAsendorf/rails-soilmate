# How a crop grows in one region: the local planting months (no hemisphere conversion needed),
# days to the first harvest there, and a local tip.
class CreateCropRegions < ActiveRecord::Migration[8.1]
  def change
    create_table :crop_regions do |t|
      t.references :crop, null: false, foreign_key: true
      t.references :region, null: false, foreign_key: true
      t.integer :sow_from_month
      t.integer :sow_to_month
      t.integer :days_to_harvest
      t.text :local_tip
      t.timestamps
    end
    add_index :crop_regions, %i[crop_id region_id], unique: true
  end
end
