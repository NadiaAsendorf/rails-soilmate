require_relative "crops" # CROP_CATALOG
require_relative "crop_guides" # CROP_GUIDES: watch out, ready to pick, care tip
require_relative "crop_stories" # CROP_STORIES: about this crop
require_relative "crop_lessons" # CROP_LESSONS: origin, sowing, watering, problems, neighbours, kitchen, keeping
require_relative "crop_dry_days" # CROP_DRY_DAYS: how long it lasts without water (away mode)

# The demo gardeners, with their spaces, plans, tasks, harvests and notifications. Used by db/seeds.rb
# (after the crop catalog) and by `bin/rails demo:reset` (lib/tasks/demo.rake), which replaces only these
# four accounts, so it's safe on Heroku: everyone else's data stays. Needs the crop catalog.
#
#   DemoAccounts.reset!   # delete the demo accounts if they exist, then create them again
#
# #call reads top to bottom like the seed script it was; the helpers it uses are below it.
class DemoAccounts
  EMAILS = %w[elena@soilmate.com maria@soilmate.com ana@soilmate.com bruno@soilmate.com].freeze
  PASSWORD = "Soilmate123!"

  # How each crop is picked: every how many days, how many grams a picking (a plausible range for the
  # area in these plans) and at most how many pickings (a lettuce or a radish is picked once or twice)
  PICKING = {
    "Cherry Tomato" => [4, 250..650, 20], "Courgette" => [5, 300..800, 12], "Climbing Beans" => [4, 150..380, 14],
    "Bush Beans" => [5, 150..320, 8], "Snack Cucumber" => [4, 200..450, 12], "Sweet Pepper" => [7, 200..420, 8],
    "Chilli Pepper" => [10, 50..140, 8], "Aubergine" => [7, 300..650, 8], "Sweetcorn" => [5, 500..900, 4],
    "Lettuce" => [7, 150..320, 5], "Coriander" => [6, 30..80, 6], "Basil" => [6, 40..110, 10],
    "Spring Onion" => [10, 100..240, 4], "Radish" => [6, 120..250, 3], "Swiss Chard" => [7, 200..420, 10],
    "Kale" => [7, 150..320, 10], "Pak Choi" => [10, 250..480, 3], "Rocket" => [6, 60..140, 5],
    "Baby Spinach" => [7, 80..180, 4]
  }.freeze

  # The catalog crops that aren't in the database yet (all of them on an empty database). Existing crops
  # are left as they are, so this never changes a live app's catalog.
  def self.add_missing_catalog_crops
    known = Crop.pluck(:name)
    CROP_CATALOG.reject { |attributes| known.include?(attributes[:name]) }.each do |attributes|
      name = attributes[:name]
      Crop.create!(attributes.merge(CROP_GUIDES.fetch(name, {}), CROP_LESSONS.fetch(name, {}),
                                    story: CROP_STORIES[name], dry_days: CROP_DRY_DAYS[name]))
    end
  end

  def self.reset!
    add_missing_catalog_crops
    users = User.where(email: EMAILS)
    # The crops the AI added keep existing; they just lose their suggester until #call sets the new one
    Crop.where(suggested_by: users).update_all(suggested_by_id: nil)
    users.destroy_all
    new.call
  end

  def call
    @dice = Random.new(2026) # the same "random" harvest weights every run
    crop = ->(name) { Crop.find_by!(name: name) }

    puts "Creating users and spaces..."
    # Four gardeners in four climates: Berlin (northern hemisphere, winter now), São Paulo (southern
    # hemisphere, seasons flipped), Rio (tropical, no cold season) and Barichara, Colombia (tropical
    # highlands: a dry season and two rainy seasons). The two demo accounts have a history:
    # Elena started 3 months ago, Maria a year ago.
    elena = User.create!(email: "elena@soilmate.com", password: PASSWORD, first_name: "Elena",
                         food_preferences: "tomatoes, basil, salads", weekly_minutes: 25,
                         care_style: "daily_ritual", household_adults: 2, household_kids: 0,
                         created_at: Date.today - 92)
    maria = User.create!(email: "maria@soilmate.com", password: PASSWORD, first_name: "Maria",
                         food_preferences: "tomatoes, beans, coriander, peppers, salads", weekly_minutes: 150,
                         care_style: "weekend_batch", household_adults: 2, household_kids: 2,
                         created_at: Date.today - 365)
    ana = User.create!(email: "ana@soilmate.com", password: PASSWORD, first_name: "Ana",
                       food_preferences: "herbs, tomatoes", weekly_minutes: 60,
                       care_style: "weekend_batch", household_adults: 2, household_kids: 0)
    # Bruno is an admin: when he logs in, a dialog asks him to review the crops the AI added
    bruno = User.create!(email: "bruno@soilmate.com", password: PASSWORD, first_name: "Bruno", admin: true,
                         food_preferences: "leafy greens, beans", weekly_minutes: 120,
                         care_style: "daily_ritual", household_adults: 2, household_kids: 1)

    # Regions are countries (ISO codes). In the app they come from the city drop list or CityLocator.
    germany = Region.for_code("DE", name: "Germany")
    brazil = Region.for_code("BR", name: "Brazil")
    colombia = Region.for_code("CO", name: "Colombia")

    elena_balcony = Space.create!(user: elena, region: germany, name: "Berlin Balcony", kind: "balcony", city: "Berlin",
                                  latitude: 52.52, longitude: 13.40, area_m2: 6, sun_hours_per_day: 6.5,
                                  orientation: "south", growing_methods: %w[pots], soil_depth: "medium",
                                  covered: false, wind: "some_wind", water_access: "tap_nearby",
                                  created_at: Date.today - 92)
    # Maria, Barichara (Santander, 1,300 m): a vegetable patch in the ground behind the house and two raised
    # beds by the kitchen door
    maria_patch = Space.create!(user: maria, region: colombia, name: "Vegetable patch", kind: "garden", city: "Barichara",
                                latitude: 6.63, longitude: -73.22, length_m: 6, width_m: 3, sun_hours_per_day: 7,
                                orientation: "west", growing_methods: %w[in_ground], soil_depth: "deep",
                                covered: false, wind: "some_wind", water_access: "tap_nearby",
                                created_at: Date.today - 365)
    maria_beds = Space.create!(user: maria, region: colombia, name: "Kitchen raised beds", kind: "garden",
                               city: "Barichara", latitude: 6.63, longitude: -73.22, length_m: 3, width_m: 2,
                               sun_hours_per_day: 6, orientation: "east", growing_methods: %w[raised_bed],
                               soil_depth: "deep", covered: false, wind: "sheltered", water_access: "tap_nearby",
                               created_at: Date.today - 330)
    ana_balcony = Space.create!(user: ana, region: brazil, name: "São Paulo Balcony", kind: "balcony", city: "São Paulo",
                                latitude: -23.55, longitude: -46.63, area_m2: 4, sun_hours_per_day: 5,
                                orientation: "north", growing_methods: %w[railing_boxes], soil_depth: "shallow",
                                covered: true, wind: "windy", water_access: "carry_water")
    bruno_garden = Space.create!(user: bruno, region: brazil, name: "Rio Backyard", kind: "garden", city: "Rio de Janeiro",
                                 latitude: -22.91, longitude: -43.17, area_m2: 12, sun_hours_per_day: 7,
                                 orientation: "east", growing_methods: %w[raised_bed], soil_depth: "deep",
                                 covered: false, wind: "sheltered", water_access: "tap_nearby")



    puts "Creating crops the AI added (waiting for Bruno's review)..."

    malabar = seed_ai_crop(
      suggested_by: ana, region: brazil, name: "Malabar Spinach", category: "leafy", sun_hours_min: 4,
      sow_from_month: 9, sow_to_month: 3, days_to_harvest: 60, min_temp_c: 12, max_temp_c: 38, min_depth_cm: 25,
      spacing_cm: 30, yield_g_per_m2: 3000, price_cents_per_kg: 800, co2_g_per_kg: 1100, plastic_g_per_kg: 25,
      start_with: "seeds", care_tip: "Give it a trellis or a string to climb: it grows fast in the heat.",
      watch_out: "Snails love the young leaves.", ready_sign: "Leaves are as big as your palm and glossy.",
      local: { sow_from_month: 9, sow_to_month: 3, days_to_harvest: 60,
               local_tip: "Called bertalha in Brazil. Sow when the rains start; it loves heat and humidity." }
    )
    kohlrabi = seed_ai_crop(
      suggested_by: elena, region: germany, name: "Kohlrabi", category: "veg", sun_hours_min: 5,
      sow_from_month: 3, sow_to_month: 8, days_to_harvest: 55, min_temp_c: 2, max_temp_c: 28, min_depth_cm: 20,
      spacing_cm: 25, yield_g_per_m2: 2500, price_cents_per_kg: 300, co2_g_per_kg: 900, plastic_g_per_kg: 20,
      start_with: "seeds", care_tip: "Water evenly, or the bulbs split.",
      watch_out: "Cabbage white caterpillars: check under the leaves.", ready_sign: "Bulbs are the size of a tennis ball.",
      local: { sow_from_month: 3, sow_to_month: 8, days_to_harvest: 55,
               local_tip: "A German favourite: sow every few weeks from March for a steady supply." }
    )

    # The same plant grows in more than one country, each with its OWN planting months and tip
    # (CropRegion). In the app this happens when the AI suggests the crop again in another country
    # (CropCreator adds the region instead of a second crop).
    india = Region.for_code("IN", name: "India")
    austria = Region.for_code("AT", name: "Austria")
    malabar.crop_regions.find_or_create_by!(region: india) do |crop_region|
      crop_region.assign_attributes(sow_from_month: 6, sow_to_month: 8, days_to_harvest: 55,
                                    local_tip: "Called poi in India, where it comes from. Sow with the monsoon rains.")
    end
    kohlrabi.crop_regions.find_or_create_by!(region: austria) do |crop_region|
      crop_region.assign_attributes(sow_from_month: 4, sow_to_month: 7, days_to_harvest: 60,
                                    local_tip: "In the Alps sow from April, once the nights stay above freezing.")
    end

    puts "Creating plans..."
    elena_plan = seed_plan(elena_balcony, title: "Winter windowsill",
                                          summary: "Quick greens on the windowsill while it's cold, and garlic for next summer.",
                                          plantings: [
                                            { crop: crop.("Microgreens"), container: "seed tray", area_m2: 0.5, days_ago: 8, stage: "growing" },
                                            { crop: crop.("Pea Shoots"), container: "seed tray", area_m2: 0.5, days_ago: 15, stage: "growing" },
                                            { crop: crop.("Garlic"), container: "railing planter", area_m2: 1, days_ago: 40, stage: "seedling" }
                                          ])
    ana_plan = seed_plan(ana_balcony, title: "Balcony herbs and tomatoes",
                                      summary: "Cherry tomatoes and herbs in pots, ready for summer salads and pesto.",
                                      plantings: [
                                        { crop: crop.("Cherry Tomato"), variety: "Sungold", container: "20L grow bag", area_m2: 1, days_ago: 30, stage: "growing" },
                                        { crop: crop.("Basil"), variety: "Genovese", container: "pot", area_m2: 0.5, days_ago: 50, stage: "harvesting" },
                                        { crop: crop.("Rocket"), container: "railing planter", area_m2: 1, days_ago: 20, stage: "growing" },
                                        # Added by the AI when Ana approved this plan (see above)
                                        { crop: malabar, container: "railing planter", area_m2: 1, days_ago: 12, stage: "seedling" }
                                      ])
    bruno_plan = seed_plan(bruno_garden, title: "Backyard greens and beans",
                                         summary: "Salads and chard for the family, with climbing beans along the fence.",
                                         plantings: [
                                           { crop: crop.("Lettuce"), variety: "Romaine", container: "raised bed", area_m2: 3, days_ago: 10, stage: "seedling" },
                                           { crop: crop.("Swiss Chard"), variety: "Rainbow", container: "raised bed", area_m2: 3, days_ago: 25, stage: "growing" },
                                           { crop: crop.("Climbing Beans"), container: "raised bed", area_m2: 4, days_ago: 35, stage: "growing" }
                                         ])

    # Elena's first season, 3 months ago: autumn salads in pots, picked through October and November
    elena_autumn = seed_plan(elena_balcony, title: "Autumn salads", status: "archived", starts_ago: 90,
                                            summary: "Fast salads and radishes in pots before the frost.",
                                            plantings: [
                                              { crop: crop.("Radish"), container: "pot", area_m2: 0.5 },
                                              { crop: crop.("Rocket"), container: "railing planter", area_m2: 1 },
                                              { crop: crop.("Lettuce"), variety: "Oak leaf", container: "railing planter", area_m2: 1 },
                                              { crop: crop.("Baby Spinach"), container: "pot", area_m2: 0.5 }
                                            ])
    elena_autumn.plantings.each { |planting| seed_harvests(planting, until_ago: 41) }
    elena_autumn.plantings.find_by(crop: crop.("Radish")).harvests.order(:harvested_on).first
                .update!(note: "My first harvest ever!")

    puts "Creating Maria's year in Barichara..."
    # A year of seasons: in the tropics anything grows in any month; the rains decide. Dry season last
    # December, the first rains from April, the second rains from September (now ending).
    patch_dry = seed_plan(maria_patch, title: "Dry season peppers", status: "archived", starts_ago: 360,
                                       summary: "Peppers and aubergines that like the heat, watered at dawn.",
                                       plantings: [
                                         { crop: crop.("Chilli Pepper"), variety: "Ají dulce", container: "in the ground", area_m2: 2 },
                                         { crop: crop.("Sweet Pepper"), container: "in the ground", area_m2: 4 },
                                         { crop: crop.("Aubergine"), container: "in the ground", area_m2: 4 },
                                         { crop: crop.("Bush Beans"), container: "in the ground", area_m2: 4 }
                                       ])
    patch_rains = seed_plan(maria_patch, title: "First rains", status: "archived", starts_ago: 230,
                                         summary: "Corn, beans and squash together, sown with the first rains.",
                                         plantings: [
                                           { crop: crop.("Sweetcorn"), container: "in the ground", area_m2: 5 },
                                           { crop: crop.("Climbing Beans"), container: "in the ground", area_m2: 4 },
                                           { crop: crop.("Courgette"), container: "in the ground", area_m2: 4 },
                                           { crop: crop.("Cherry Tomato"), container: "in the ground", area_m2: 4 }
                                         ])
    maria_patch_plan = seed_plan(maria_patch, title: "Second rains vegetables", starts_ago: 95,
                                              summary: "Tomatoes, courgettes, beans and cucumbers for the family, sown " \
                                                       "with the second rains.",
                                              plantings: [
                                                { crop: crop.("Cherry Tomato"), variety: "Chonto", container: "in the ground", area_m2: 4 },
                                                { crop: crop.("Courgette"), container: "in the ground", area_m2: 3 },
                                                { crop: crop.("Climbing Beans"), container: "in the ground", area_m2: 4 },
                                                { crop: crop.("Snack Cucumber"), container: "in the ground", area_m2: 3 },
                                                { crop: crop.("Sweet Pepper"), container: "in the ground", area_m2: 3, days_ago: 75 }
                                              ])
    beds_herbs = seed_plan(maria_beds, title: "Herbs and salads", status: "archived", starts_ago: 330,
                                       summary: "Everything for the kitchen a few steps from the door.",
                                       plantings: [
                                         { crop: crop.("Lettuce"), container: "raised bed", area_m2: 1.5 },
                                         { crop: crop.("Coriander"), container: "raised bed", area_m2: 1 },
                                         { crop: crop.("Basil"), container: "raised bed", area_m2: 1 },
                                         { crop: crop.("Spring Onion"), container: "raised bed", area_m2: 1 },
                                         { crop: crop.("Radish"), container: "raised bed", area_m2: 1 }
                                       ])
    beds_greens = seed_plan(maria_beds, title: "Leafy greens", status: "archived", starts_ago: 200,
                                        summary: "Chard, kale and pak choi to pick leaf by leaf.",
                                        plantings: [
                                          { crop: crop.("Swiss Chard"), container: "raised bed", area_m2: 2 },
                                          { crop: crop.("Kale"), container: "raised bed", area_m2: 2 },
                                          { crop: crop.("Pak Choi"), container: "raised bed", area_m2: 1 },
                                          { crop: crop.("Rocket"), container: "raised bed", area_m2: 1 }
                                        ])
    maria_beds_plan = seed_plan(maria_beds, title: "Kitchen beds", starts_ago: 65,
                                            summary: "Salad, herbs and chard by the kitchen door.",
                                            plantings: [
                                              { crop: crop.("Lettuce"), variety: "Batavia", container: "raised bed", area_m2: 1.5 },
                                              { crop: crop.("Basil"), container: "raised bed", area_m2: 1 },
                                              { crop: crop.("Coriander"), container: "raised bed", area_m2: 1, days_ago: 45 },
                                              { crop: crop.("Swiss Chard"), container: "raised bed", area_m2: 1.5 },
                                              { crop: crop.("Spring Onion"), container: "raised bed", area_m2: 1 }
                                            ])
    # Each earlier plan's season ends when the next one starts
    [[patch_dry, 230], [patch_rains, 95], [beds_herbs, 200], [beds_greens, 65]].each do |plan, ended_ago|
      plan.plantings.each { |planting| seed_harvests(planting, until_ago: ended_ago) }
    end
    patch_dry.plantings.find_by(crop: crop.("Chilli Pepper")).harvests.order(:harvested_on).first
             .update!(note: "First ají for the hogao")
    maria_patch_plan.plantings.each { |planting| seed_harvests(planting) }
    maria_beds_plan.plantings.each { |planting| seed_harvests(planting) }
    maria_patch_plan.plantings.find_by(crop: crop.("Cherry Tomato")).harvests.order(:harvested_on).first
                    .update!(note: "Sweet as candy, the kids ate them in the garden")

    puts "Creating tasks and guide steps..."
    # Three weeks of care with step-by-step guides, from the crops' own guidance.
    # use_ai: false keeps seeding fast, free and the same every time.
    [elena_plan, ana_plan, bruno_plan, maria_patch_plan, maria_beds_plan].each do |plan|
      CareTaskPlanner.new(plan, use_ai: false).call
    end

    check = ana_plan.tasks.create!(planting: ana_plan.plantings.find_by(crop: crop.("Cherry Tomato")),
                                   title: "Tie the tomato to its stake", due_on: Date.today, kind: "maintenance",
                                   description: "Loosely tie the main stem so it doesn't bend in the wind.",
                                   tools_required: "soft string", priority: "important", time_of_day: "evening",
                                   duration_min: 10)
    GuideStep.create!(task: check, position: 1, title: "Find the main stem",
                      body: "Follow the thickest stem up from the soil.")
    GuideStep.create!(task: check, position: 2, title: "Tie a loose figure eight",
                      body: "Loop the string around the stake and the stem in a figure eight, not tight.",
                      callout_kind: "tip", callout_text: "Leave room for the stem to grow thicker.")

    puts "Creating harvests..."
    ana_basil = ana_plan.plantings.find_by(crop: crop.("Basil"))
    Harvest.create!(planting: ana_basil, harvested_on: Date.today - 9, weight_g: 40, note: "First basil harvest!")
    Harvest.create!(planting: ana_basil, harvested_on: Date.today - 2, weight_g: 60, note: "Made pesto")
    elena_shoots = elena_plan.plantings.find_by(crop: crop.("Pea Shoots"))
    Harvest.create!(planting: elena_shoots, harvested_on: Date.today - 1, weight_g: 80, note: "On toast")

    puts "Creating notification examples..."


    # Elena, Berlin (winter): frost tonight, a forgotten task, microgreens ready to cut
    seed_weather_alert(elena_plan, title: "Cold night ahead (-2 °C): protect your garlic",
                                   due_on: Date.today, time_of_day: "evening",
                                   steps: [["Bring pots inside or against the wall",
                                            "Small pots can go inside for the night; big ones closer to the house wall."],
                                           ["Cover what stays out",
                                            "Drape garden fleece, an old sheet or a cardboard box over the plants."]])
    elena_microgreens = elena_plan.plantings.find_by(crop: crop.("Microgreens"))
    seed_missed_task(elena_plan, planting: elena_microgreens, title: "Turn the seed trays",
                                 description: "Turn the trays so the shoots grow straight, not towards the window.",
                                 days_ago: 2)
    elena_microgreens.update!(stage: "harvesting") # ready to pick


    elena_shoots_planting = elena_plan.plantings.find_by(crop: crop.("Pea Shoots"))
    elena_garlic = elena_plan.plantings.find_by(crop: crop.("Garlic"))
    seed_today_task(elena_plan, planting: elena_shoots_planting, title: "Mist the pea shoots", kind: "watering",
                                time_of_day: "morning", duration_min: 2,
                                steps: [["Check the soil", "Press a finger in: water only if it feels dry."],
                                        ["Mist gently", "Spray until the top is damp, not soaked."]])
    seed_today_task(elena_plan, planting: elena_microgreens, title: "Harvest a handful of microgreens", kind: "care",
                                time_of_day: "afternoon", duration_min: 5,
                                steps: [["Use clean scissors", "Cut just above the soil, where the stems are green."],
                                        ["Rinse and eat", "Rinse in cold water and use them the same day."]])
    seed_today_task(elena_plan, planting: elena_garlic, title: "Check the garlic for yellow leaves", kind: "care",
                                time_of_day: "anytime", duration_min: 3,
                                steps: [["Look at the tips", "A little yellow at the tips is normal in winter."],
                                        ["Feel the soil", "Soggy soil rots the cloves: let it dry out a bit."]])
    seed_today_task(elena_plan, planting: elena_garlic, title: "Top up the planter's mulch", kind: "maintenance",
                                time_of_day: "afternoon", duration_min: 10, priority: "important",
                                steps: [["Add a thin layer", "Spread 2–3 cm of straw or leaves over the soil."],
                                        ["Keep it off the shoots", "Leave a little gap around each green shoot."]])

    # Ana, São Paulo (summer): a hot day tomorrow and basil flowers she didn't pinch
    seed_weather_alert(ana_plan, title: "Hot day tomorrow (34 °C): keep your cherry tomato and basil cool",
                                 due_on: Date.tomorrow, time_of_day: "morning",
                                 steps: [["Water early", "Water deeply in the early morning, before the heat."],
                                         ["Give some shade",
                                          "At midday, move pots into the shade or hang a light cloth over them."]])
    seed_missed_task(ana_plan, planting: ana_basil, title: "Pinch off the basil flowers",
                               description: "Flowers make the leaves bitter: pinch them off above a pair of leaves.",
                               days_ago: 3)

    # Bruno, Rio: heavy rain tomorrow and his first chard of the week
    seed_weather_alert(bruno_plan, title: "Heavy rain tomorrow (32 mm): you may not need to water",
                                   due_on: Date.tomorrow, time_of_day: "morning",
                                   steps: [["Skip watering if the rain reaches them",
                                            "Check whether your plants actually get rain before you skip it."],
                                           ["Check the drainage",
                                            "Make sure water can run out of the beds, so the roots don't sit in water."]])
    bruno_chard = bruno_plan.plantings.find_by(crop: crop.("Swiss Chard"))
    Harvest.create!(planting: bruno_chard, harvested_on: Date.today - 3, weight_g: 250, note: "First chard leaves")

    # Maria, Barichara (dry season starting): a hot dry spell, and the beans she meant to tie up
    seed_weather_alert(maria_patch_plan, title: "Hot, dry afternoon tomorrow (33 °C): water deeply at dawn",
                                         due_on: Date.tomorrow, time_of_day: "morning",
                                         steps: [["Water before 8 am",
                                                  "A slow, deep watering at the roots lasts through the heat."],
                                                 ["Mulch the beds",
                                                  "Dry grass or leaves over the soil keep the water in."]])
    seed_missed_task(maria_patch_plan, planting: maria_patch_plan.plantings.find_by(crop: crop.("Climbing Beans")),
                                       title: "Guide the beans up their canes",
                                       description: "Wind the loose shoots around the canes, the way they twist.",
                                       days_ago: 2)

  end

  private

  # Pickings from the day a crop is ready until `until_ago` days ago (the end of its season, or yesterday)
  def seed_harvests(planting, until_ago: 1)
    every, grams, max_picks = PICKING.fetch(planting.crop.name)
    day = planting.expected_harvest_on
    last = Date.today - until_ago
    picks = 0
    while day <= last && picks < max_picks
      Harvest.create!(planting: planting, harvested_on: day, weight_g: @dice.rand(grams).round(-1),
                      created_at: day)
      picks += 1
      day += every
    end
  end

  # A plan with plantings that started some time ago, so progress bars and
  # harvests have something to show. Estimates come from PlanEstimates, like real plans.
  # An archived plan (an earlier season) has its crops done.
  def seed_plan(space, title:, summary:, plantings:, starts_ago: 40, status: "active")
    plan = Plan.create!(space: space, title: title, summary: summary, starts_on: Date.today - starts_ago,
                        status: status, created_at: Date.today - starts_ago)
    plantings.each do |attributes|
      days = attributes.delete(:days_ago) || starts_ago
      crop = attributes[:crop]
      attributes = attributes.merge(stage: "done", stage_chosen: true) if status == "archived"
      plan.plantings.create!(attributes.merge(planted_on: Date.today - days,
                                              expected_harvest_on: Date.today - days + crop.days_to_harvest))
    end
    plan.update!(PlanEstimates.new(plan).call)
    plan
  end

  # In the app these come from a planning chat: the AI proposes a crop people grow in the
  # gardener's country, and CropCreator saves it when the plan is approved ("pending" until an
  # admin approves it, with its local planting months in CropRegion). No AI photo here, so the
  # seeds stay free: they show the forest photo until one is painted (CropPhotoJob).
  # Kept if it's already there (demo:reset on Heroku), with the new demo gardener as its suggester.
  def seed_ai_crop(suggested_by:, region:, local:, **attributes)
    crop = Crop.find_by(name: attributes[:name]) ||
           Crop.create!(attributes.merge(source: "ai", status: "pending", suggested_by: suggested_by))
    crop.update!(suggested_by: suggested_by)
    crop.crop_regions.find_or_create_by!(region: region) { |crop_region| crop_region.assign_attributes(local) }
    crop
  end

  # So the bell and the notifications page (NotificationFeed) have something to show in the demo:
  # a weather alert per gardener, a task left over from the last days, a crop ready to pick
  # and a harvest this week. Weather alerts look exactly like the ones WeatherAlerts creates.
  def seed_weather_alert(plan, title:, due_on:, time_of_day:, steps:)
    task = plan.tasks.create!(kind: "weather_alert", priority: "important", duration_min: 10,
                              title: title, due_on: due_on, time_of_day: time_of_day)
    steps.each_with_index do |(step_title, body), index|
      task.guide_steps.create!(position: index + 1, title: step_title, body: body)
    end
  end

  # A care task that should have been done a few days ago (shows as "tasks waiting from the last days")
  def seed_missed_task(plan, planting:, title:, description:, days_ago:)
    plan.tasks.create!(planting: planting, kind: "care", title: title, description: description,
                       due_on: Date.today - days_ago, time_of_day: "morning", duration_min: 5)
  end

  # A fuller Today for the demo: a few more of Elena's tasks due today, each with a short guide
  def seed_today_task(plan, planting:, title:, kind:, time_of_day:, duration_min:, steps:, priority: "normal")
    task = plan.tasks.create!(planting: planting, title: title, kind: kind, time_of_day: time_of_day,
                              duration_min: duration_min, priority: priority, due_on: Date.today)
    steps.each_with_index do |(step_title, body), index|
      task.guide_steps.create!(position: index + 1, title: step_title, body: body)
    end
  end

end
