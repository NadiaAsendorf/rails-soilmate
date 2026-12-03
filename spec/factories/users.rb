FactoryBot.define do
  factory :user do
    sequence(:email) { |n| "gardener#{n}@soilmate.com" }
    password { "Soilmate123!" }
    first_name { "Elena" }
    food_preferences { "tomatoes, basil" }
    weekly_minutes { 25 }
    care_style { "daily_ritual" }
    household_adults { 2 }
    household_kids { 0 }
  end
end
