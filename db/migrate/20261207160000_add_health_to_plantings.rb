# How a planting is doing, apart from its growth stage: fine, has issues, or died.
# Kept separate, so a plant with issues still shows how far it had grown.
class AddHealthToPlantings < ActiveRecord::Migration[8.1]
  def change
    add_column :plantings, :health, :string, default: "healthy", null: false
  end
end
