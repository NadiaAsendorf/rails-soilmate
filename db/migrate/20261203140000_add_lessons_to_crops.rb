# Learning texts for the crop page: where it comes from, how to sow or plant it, how to water it,
# good neighbours and how to use it in the kitchen (seeded from db/seeds/crop_lessons.rb).
class AddLessonsToCrops < ActiveRecord::Migration[8.1]
  def change
    add_column :crops, :origin, :string
    add_column :crops, :how_to_sow, :text
    add_column :crops, :watering, :text
    add_column :crops, :companions, :text
    add_column :crops, :in_the_kitchen, :text
  end
end
