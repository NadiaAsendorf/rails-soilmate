FactoryBot.define do
  factory :space do
    user
    name { "Berlin Balcony" }
    kind { "balcony" }
    city { "Berlin" }
    latitude { 52.52 }
    longitude { 13.40 }
    area_m2 { 6 }
    sun_hours_per_day { 6.5 }
    orientation { "south" }
  end
end
