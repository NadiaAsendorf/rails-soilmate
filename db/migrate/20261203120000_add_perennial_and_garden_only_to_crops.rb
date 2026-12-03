# perennial: comes back and gives a harvest every year (berries, rhubarb, most herbs).
# garden_only: needs real ground or a big bed (sweetcorn, raspberries, rhubarb), see CropFinder.
class AddPerennialAndGardenOnlyToCrops < ActiveRecord::Migration[8.1]
  def change
    add_column :crops, :perennial, :boolean, default: false, null: false
    add_column :crops, :garden_only, :boolean, default: false, null: false
  end
end
