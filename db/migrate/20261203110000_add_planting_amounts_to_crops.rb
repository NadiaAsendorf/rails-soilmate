# How much to plant: distance between plants, whether to start from seeds or young plants,
# and how many seeds (or cloves) a typical packet (or bulb) has. Used by PlantingQuantity.
class AddPlantingAmountsToCrops < ActiveRecord::Migration[8.1]
  def change
    add_column :crops, :spacing_cm, :integer
    add_column :crops, :start_with, :string # seeds, young_plants, cloves or seed_potatoes
    add_column :crops, :seeds_per_packet, :integer
  end
end
