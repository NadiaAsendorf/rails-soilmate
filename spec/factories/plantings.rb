FactoryBot.define do
  factory :planting do
    plan
    crop
    variety { "San Marzano" }
    container { "20L grow bag" }
    area_m2 { 1.5 }
    planted_on { Date.today - 30 }
    expected_harvest_on { Date.today + 50 }
  end
end
