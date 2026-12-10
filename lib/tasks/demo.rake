# The demo accounts on a live app (Heroku), without touching anyone else:
#
#   heroku run bin/rails demo:reset -a soilmate
#
# Replaces elena@, maria@, ana@ and bruno@soilmate.com (password Soilmate123!) with fresh demo data and adds any
# catalog crop that's missing. Unlike db:seed, it never deletes other users or changes existing crops.
namespace :demo do
  desc "Replace the 4 demo accounts with fresh demo data (safe on production: nobody else is touched)"
  task reset: :environment do
    require Rails.root.join("db/seeds/demo_accounts")

    DemoAccounts.reset!
    puts "Demo accounts ready: #{DemoAccounts::EMAILS.join(', ')} (password #{DemoAccounts::PASSWORD})"
  end
end
