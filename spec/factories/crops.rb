FactoryBot.define do
  factory :crop do
    # Crop names must be unique, so each factory crop gets a number
    sequence(:name) { |n| "Cherry Tomato #{n}" }
    category { "fruit" }
    sun_hours_min { 6 }
    sow_from_month { 3 }
    sow_to_month { 5 }
    days_to_harvest { 80 }
    min_temp_c { 5 }
    max_temp_c { 32 }
    yield_g_per_m2 { 4000 }
    price_cents_per_kg { 900 }
    co2_g_per_kg { 1400 }
    plastic_g_per_kg { 30 }
    min_depth_cm { 30 }
    spacing_cm { 50 }
    start_with { "seeds" }
    seeds_per_packet { 20 }

    # A crop the AI suggested (see CropCreator)
    trait :from_ai do
      source { "ai" }
      status { "pending" }
    end
  end
end
