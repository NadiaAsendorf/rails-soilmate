require_relative "seeds/demo_accounts" # DemoAccounts (and the crop catalog files it loads)

puts "Cleaning database..."
Message.destroy_all
Chat.destroy_all
GuideStep.destroy_all
Task.destroy_all
Harvest.destroy_all
Planting.destroy_all
Plan.destroy_all
Space.destroy_all
Crop.destroy_all # also their regions (CropRegion)
Region.destroy_all
User.destroy_all

puts "Creating #{CROP_CATALOG.size} crops..."
DemoAccounts.add_missing_catalog_crops # the whole catalog, on the empty database

puts "Creating the demo gardeners: Elena and Maria..."
DemoAccounts.new.call

puts "Done! #{User.count} users, #{Space.count} spaces, #{Crop.count} crops, #{Plan.count} plans, " \
     "#{Planting.count} plantings, #{Task.count} tasks, #{Harvest.count} harvests."
puts "Log in as elena@gmail.com or maria@gmail.com with password Soilmate123! (tatiana@gmail.com is free for the live sign-up)"
