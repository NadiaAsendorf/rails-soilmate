# The largest area that makes sense for a crop in one plan (m²), e.g. 0.25 for pea shoots:
# they grow in a couple of seed trays, not on 2 m². nil = no limit. See Crop#fit_area.
class AddMaxAreaToCrops < ActiveRecord::Migration[8.1]
  def change
    add_column :crops, :max_area_m2, :decimal, precision: 4, scale: 2
  end
end
