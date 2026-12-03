# More learning texts for the crop page: common problems with how to prevent them, and how to
# keep a big harvest (seeded from db/seeds/crop_lessons.rb). watch_out stays the short version
# used in care tasks and AI prompts.
class AddProblemsAndPreservingToCrops < ActiveRecord::Migration[8.1]
  def change
    add_column :crops, :problems, :text
    add_column :crops, :preserving, :text
  end
end
