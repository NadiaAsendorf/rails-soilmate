# The crop page's growing guide is a learning path: the lessons the gardener ticked "Got it"
# (Planting::LESSONS keys, e.g. ["sow", "watering"]). Empty = nothing learned yet.
class AddLearnedLessonsToPlantings < ActiveRecord::Migration[8.1]
  def change
    add_column :plantings, :learned_lessons, :string, array: true, default: [], null: false
  end
end
