# A short "about this crop" story for the planting page: origin, flavour, fun facts.
class AddStoryToCrops < ActiveRecord::Migration[8.1]
  def change
    add_column :crops, :story, :text
  end
end
