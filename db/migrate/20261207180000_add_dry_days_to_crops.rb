# How many days a crop lasts without water (away mode, TripPrep). The catalog is already seeded on
# Heroku, so the values from db/seeds/crop_dry_days.rb are filled in here too.
class AddDryDaysToCrops < ActiveRecord::Migration[8.1]
  def up
    add_column :crops, :dry_days, :integer

    require Rails.root.join("db/seeds/crop_dry_days")
    CROP_DRY_DAYS.each do |name, days|
      execute ActiveRecord::Base.sanitize_sql(["UPDATE crops SET dry_days = ? WHERE name = ?", days, name])
    end
  end

  def down
    remove_column :crops, :dry_days
  end
end
