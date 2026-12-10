# The demo accounts on a live app (Heroku), without touching anyone else:
#
#   heroku run bin/rails demo:reset -a soilmate
#
# Replaces elena@gmail.com and maria@gmail.com (password Soilmate123!) with fresh demo data, deletes
# tatiana@gmail.com (signed up live in the demo, so her sign-up works again) and the old …@soilmate.com demo
# accounts, and adds any catalog crop that's missing.
# Unlike db:seed, it never deletes other users or changes existing crops.
namespace :demo do
  desc "Replace the demo accounts (Elena, Maria) and free Tatiana's email (safe on production: nobody else is touched)"
  task reset: :environment do
    require Rails.root.join("db/seeds/demo_accounts")

    DemoAccounts.reset!
    puts "Demo accounts ready: #{DemoAccounts::EMAILS.join(', ')} (password #{DemoAccounts::PASSWORD}); " \
         "#{DemoAccounts::LIVE_DEMO_EMAILS.join(', ')} is free to sign up"
  end
end
