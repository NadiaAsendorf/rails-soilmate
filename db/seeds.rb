puts "Cleaning database..."
GuideStep.destroy_all
Task.destroy_all
Harvest.destroy_all
Planting.destroy_all
Plan.destroy_all
Space.destroy_all
Crop.destroy_all
User.destroy_all

puts "Creating users..."
ana = User.create!(
  email: "ana@soilmate.com",
  password: "123456",
  first_name: "Ana",
  food_preferences: "herbs, tomatoes",
  weekly_minutes: 60,
  care_style: "weekend_batch",
  household_adults: 2,
  household_kids: 0
)

bruno = User.create!(
  email: "bruno@soilmate.com",
  password: "123456",
  first_name: "Bruno",
  food_preferences: "leafy greens",
  weekly_minutes: 120,
  care_style: "daily_ritual",
  household_adults: 2,
  household_kids: 1
)

puts "Creating spaces..."
ana_balcony = Space.create!(user: ana, name: "São Paulo Balcony", kind: "balcony", city: "São Paulo",
                            latitude: -23.55, longitude: -46.63, area_m2: 4, sun_hours_per_day: 5,
                            orientation: "north")
bruno_garden = Space.create!(user: bruno, name: "Rio Backyard", kind: "garden", city: "Rio de Janeiro",
                             latitude: -22.91, longitude: -43.17, area_m2: 12, sun_hours_per_day: 7,
                             orientation: "east")

puts "Creating crops..."
tomato = Crop.create!(name: "Tomato", category: "fruit", sun_hours_min: 6, sow_from_month: 8, sow_to_month: 11,
                      days_to_harvest: 80, min_temp_c: 15, max_temp_c: 32, yield_g_per_m2: 4000,
                      price_cents_per_kg: 900, co2_g_per_kg: 1400, plastic_g_per_kg: 30)
lettuce = Crop.create!(name: "Lettuce", category: "leafy", sun_hours_min: 4, sow_from_month: 3, sow_to_month: 9,
                       days_to_harvest: 45, min_temp_c: 7, max_temp_c: 24, yield_g_per_m2: 2000,
                       price_cents_per_kg: 1200, co2_g_per_kg: 900, plastic_g_per_kg: 40)
basil = Crop.create!(name: "Basil", category: "herb", sun_hours_min: 5, sow_from_month: 9, sow_to_month: 2,
                     days_to_harvest: 60, min_temp_c: 12, max_temp_c: 35, yield_g_per_m2: 1000,
                     price_cents_per_kg: 4000, co2_g_per_kg: 600, plastic_g_per_kg: 60)

puts "Creating plans..."
ana_plan = Plan.create!(space: ana_balcony, title: "Balcony garden", summary: "Herbs and tomatoes in pots",
                        starts_on: Date.today, status: "active",
                        estimated_harvest_g: 5000, estimated_co2_saved_g: 6200,
                        estimated_money_saved_cents: 8500, estimated_plastic_saved_g: 210,
                        estimated_veg_share_percent: 3)
bruno_plan = Plan.create!(space: bruno_garden, title: "Backyard greens", summary: "Lettuce beds for salads",
                          starts_on: Date.today, status: "active",
                          estimated_harvest_g: 8000, estimated_co2_saved_g: 7200,
                          estimated_money_saved_cents: 9600, estimated_plastic_saved_g: 320,
                          estimated_veg_share_percent: 4)

puts "Creating plantings..."
ana_tomato = Planting.create!(plan: ana_plan, crop: tomato, variety: "Cherry", container: "pot",
                              area_m2: 1, planted_on: Date.today - 30,
                              expected_harvest_on: Date.today + 50, stage: "growing")
ana_basil = Planting.create!(plan: ana_plan, crop: basil, variety: "Genovese", container: "pot",
                             area_m2: 1, planted_on: Date.today - 60,
                             expected_harvest_on: Date.today, stage: "harvesting")
bruno_lettuce = Planting.create!(plan: bruno_plan, crop: lettuce, variety: "Romaine", container: "raised bed",
                                 area_m2: 4, planted_on: Date.today - 10,
                                 expected_harvest_on: Date.today + 35, stage: "seedling")

puts "Creating tasks and guide steps..."
water = Task.create!(plan: ana_plan, planting: ana_tomato, title: "Water the tomatoes",
                     description: "Water at the base of the plant", tools_required: "watering can",
                     kind: "watering", due_on: Date.today, time_of_day: "morning",
                     priority: "important", duration_min: 10, status: "pending")
GuideStep.create!(task: water, position: 1, title: "Check the soil",
                  body: "Put your finger 2cm into the soil. If it's dry, it's time to water.")
GuideStep.create!(task: water, position: 2, title: "Water slowly",
                  body: "Pour water at the base, not on the leaves.",
                  callout_kind: "tip", callout_text: "Watering in the morning helps avoid fungus.")

thin = Task.create!(plan: bruno_plan, planting: bruno_lettuce, title: "Thin the seedlings",
                    description: "Remove the weakest seedlings", tools_required: "scissors",
                    kind: "maintenance", due_on: Date.today + 3, time_of_day: "afternoon",
                    priority: "normal", duration_min: 20, status: "pending")
GuideStep.create!(task: thin, position: 1, title: "Pick the weakest",
                  body: "Leave about 20cm between each lettuce.",
                  callout_kind: "warning", callout_text: "Cut, don't pull, to protect the roots.")

puts "Creating harvests..."
Harvest.create!(planting: ana_basil, harvested_on: Date.today - 2, weight_g: 80, note: "First basil harvest!")
Harvest.create!(planting: ana_basil, harvested_on: Date.today, weight_g: 120, note: "Made pesto")

puts "Done! #{User.count} users, #{Space.count} spaces, #{Crop.count} crops, #{Plan.count} plans, " \
     "#{Planting.count} plantings, #{Task.count} tasks, #{Harvest.count} harvests."
