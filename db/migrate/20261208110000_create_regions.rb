# A region is a country, named by its ISO code ("BR", "DE", "JP"). It is created the first time
# a space in that country appears, so Soilmate works anywhere in the world.
class CreateRegions < ActiveRecord::Migration[8.1]
  def change
    create_table :regions do |t|
      t.string :code, null: false
      t.string :name, null: false
      t.timestamps
    end
    add_index :regions, :code, unique: true

    add_reference :spaces, :region, foreign_key: true
  end
end
