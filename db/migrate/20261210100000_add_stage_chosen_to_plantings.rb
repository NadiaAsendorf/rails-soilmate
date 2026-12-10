# The stage now follows the days (Planting#growth_stage) unless the gardener picked one on the crop page.
# Stages already moved away from the "seedling" default were picked by hand, so they're kept.
class AddStageChosenToPlantings < ActiveRecord::Migration[8.1]
  def up
    add_column :plantings, :stage_chosen, :boolean, default: false, null: false
    execute "UPDATE plantings SET stage_chosen = TRUE WHERE stage <> 'seedling'"
  end

  def down
    remove_column :plantings, :stage_chosen
  end
end
