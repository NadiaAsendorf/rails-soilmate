# Short beginner guidance per crop, shown on the planting page.
class AddGuideTextsToCrops < ActiveRecord::Migration[8.1]
  def change
    add_column :crops, :watch_out, :text   # the most common problems
    add_column :crops, :ready_sign, :text  # how to tell it's ready to pick
    add_column :crops, :care_tip, :text    # one tip that makes the biggest difference
  end
end
