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
  EMAILS = %w[elena@gmail.com maria@gmail.com].freeze
  # Signed up live during the demo (Tatiana), so each reset frees the email again; and the old demo accounts
  LIVE_DEMO_EMAILS = %w[tatiana@gmail.com].freeze
  OLD_EMAILS = %w[elena@soilmate.com maria@soilmate.com ana@soilmate.com bruno@soilmate.com].freeze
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
    users = User.where(email: EMAILS + LIVE_DEMO_EMAILS + OLD_EMAILS)
    # The crops the AI added keep existing; they just lose their suggester until #call sets the new one
    Crop.where(suggested_by: users).update_all(suggested_by_id: nil)
    users.destroy_all
    new.call
  end

  def call
    @dice = Random.new(2026) # the same "random" harvest weights every run
    crop = ->(name) { Crop.find_by!(name: name) }

    puts "Creating users and spaces..."
    # Two gardeners in the tropics, both with a history: Elena on a Bangkok balcony (hot all year) started
    # 3 months ago; Maria in Barichara, Colombia (tropical highlands: a dry season and two rainy seasons) a
    # year ago. A third, Tatiana, signs up live in the demo for Berlin.
    elena = User.create!(email: "elena@gmail.com", password: PASSWORD, first_name: "Elena",
                         food_preferences: "Thai cooking, basil, chillies, cucumbers", weekly_minutes: 25,
                         care_style: "daily_ritual", household_adults: 2, household_kids: 0,
                         created_at: Date.today - 92)
    maria = User.create!(email: "maria@gmail.com", password: PASSWORD, first_name: "Maria",
                         food_preferences: "tomatoes, beans, coriander, peppers, salads", weekly_minutes: 150,
                         care_style: "weekend_batch", household_adults: 2, household_kids: 2,
                         created_at: Date.today - 365)

    # Regions are countries (ISO codes). In the app they come from the city drop list or CityLocator.
    thailand = Region.for_code("TH", name: "Thailand")
    colombia = Region.for_code("CO", name: "Colombia")

    # A condo balcony in Bangkok: pots and a grow bag, sun from the morning to early afternoon
    elena_balcony = Space.create!(user: elena, region: thailand, name: "Bangkok Balcony", kind: "balcony",
                                  city: "Bangkok", latitude: 13.75, longitude: 100.50, area_m2: 4,
                                  sun_hours_per_day: 6, orientation: "east", growing_methods: %w[pots grow_bags],
                                  soil_depth: "medium",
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

    puts "Creating crops the AI added (waiting for an admin's review)..."

    malabar = seed_ai_crop(
      suggested_by: maria, region: colombia, name: "Malabar Spinach", category: "leafy", sun_hours_min: 4,
      sow_from_month: 9, sow_to_month: 3, days_to_harvest: 60, min_temp_c: 12, max_temp_c: 38, min_depth_cm: 25,
      spacing_cm: 30, yield_g_per_m2: 3000, price_cents_per_kg: 800, co2_g_per_kg: 1100, plastic_g_per_kg: 25,
      start_with: "seeds", care_tip: "Give it a trellis or a string to climb: it grows fast in the heat.",
      watch_out: "Snails love the young leaves.", ready_sign: "Leaves are as big as your palm and glossy.",
      local: { sow_from_month: 9, sow_to_month: 3, days_to_harvest: 60,
               local_tip: "Loves the warm, humid valleys: sow with the rains and give it a fence to climb." }
    )
    lemongrass = seed_ai_crop(
      suggested_by: elena, region: thailand, name: "Lemongrass", category: "herb", sun_hours_min: 5,
      sow_from_month: 5, sow_to_month: 9, days_to_harvest: 100, min_temp_c: 10, max_temp_c: 38, min_depth_cm: 30,
      spacing_cm: 40, yield_g_per_m2: 2000, price_cents_per_kg: 600, co2_g_per_kg: 900, plastic_g_per_kg: 20,
      start_with: "young_plants", perennial: true,
      care_tip: "Keep the soil moist and cut stalks from the outside so the middle keeps growing.",
      watch_out: "Leaves are sharp: wear gloves when you cut it.",
      ready_sign: "Stalks are as thick as a finger at the base.",
      local: { sow_from_month: 5, sow_to_month: 9, days_to_harvest: 90,
               local_tip: "Root a stalk from the market in a glass of water, then pot it up with the rains." }
    )
    lemongrass.update!(perennial: true)

    # The same plant grows in more than one country, each with its OWN planting months and tip
    # (CropRegion). In the app this happens when the AI suggests the crop again in another country
    # (CropCreator adds the region instead of a second crop).
    india = Region.for_code("IN", name: "India")
    malabar.crop_regions.find_or_create_by!(region: india) do |crop_region|
      crop_region.assign_attributes(sow_from_month: 6, sow_to_month: 8, days_to_harvest: 55,
                                    local_tip: "Called poi in India, where it comes from. Sow with the monsoon rains.")
    end

    puts "Creating plans..."
    # Elena's one plan, since she joined: three crops that love Bangkok's heat (all fine up to 35 °C).
    # Basil and cucumbers have been picked for weeks; the chillies need 90 days, so they're nearly ready.
    elena_plan = seed_plan(elena_balcony, title: "Thai kitchen balcony", starts_ago: 88,
                                          summary: "Thai basil, bird's eye chillies and snack cucumbers for the " \
                                                   "kitchen, all happy in the heat.",
                                          plantings: [
                                            { crop: crop.("Basil"), variety: "Thai basil", container: "pot", area_m2: 1 },
                                            { crop: crop.("Chilli Pepper"), variety: "Bird's eye", container: "pot", area_m2: 1 },
                                            { crop: crop.("Snack Cucumber"), container: "grow bag", area_m2: 1.5 }
                                          ])
    elena_plan.plantings.each { |planting| seed_harvests(planting) }
    elena_plan.plantings.find_by(crop: crop.("Basil")).harvests.order(:harvested_on).first
              .update!(note: "My first harvest ever! Straight into a pad krapow")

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
    [elena_plan, maria_patch_plan, maria_beds_plan].each do |plan|
      CareTaskPlanner.new(plan, use_ai: false).call
    end

    puts "Creating notification examples..."

    # Elena, Bangkok (dry, hot season): a hot afternoon, the cucumber she meant to guide up its string
    seed_weather_alert(elena_plan, title: "Hot afternoon tomorrow (34 °C): water early, shade the pots",
                                   due_on: Date.tomorrow, time_of_day: "morning",
                                   steps: [["Water before 8 am",
                                            "Water slowly at the roots, so it lasts through the heat."],
                                           ["Give the pots some shade",
                                            "Move small pots out of the midday sun, or hang a light cloth above them."]])
    elena_basil = elena_plan.plantings.find_by(crop: crop.("Basil"))
    elena_chillies = elena_plan.plantings.find_by(crop: crop.("Chilli Pepper"))
    elena_cucumbers = elena_plan.plantings.find_by(crop: crop.("Snack Cucumber"))
    seed_missed_task(elena_plan, planting: elena_cucumbers, title: "Guide the cucumber up its string",
                                 description: "Wind the new shoots around the string, so the fruit hangs clean.",
                                 days_ago: 2)

    seed_today_task(elena_plan, planting: elena_basil, title: "Pinch the basil tips", kind: "care",
                                time_of_day: "morning", duration_min: 3,
                                steps: [["Find the top pair of leaves", "On each stem, just above a pair of leaves."],
                                        ["Pinch them off", "It grows bushier, and stops it from flowering."]])
    seed_today_task(elena_plan, planting: elena_cucumbers, title: "Harvest the snack cucumbers", kind: "care",
                                time_of_day: "morning", duration_min: 5,
                                steps: [["Pick them small", "Finger-long and firm is perfect: big ones turn bitter."],
                                        ["Cut, don't pull", "Use scissors, so the plant isn't torn."]])
    seed_today_task(elena_plan, planting: elena_chillies, title: "Check the chillies for colour", kind: "care",
                                time_of_day: "anytime", duration_min: 3,
                                steps: [["Look for red", "Bird's eye chillies turn from green to bright red."],
                                        ["Leave the green ones", "They get hotter the longer they stay on."]])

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
  # gardener's country, and CropCreator saves it when the plan is approved (with its local planting months in
  # CropRegion). The demo doesn't show the admin's review, so these are already approved. No AI photo here, so
  # the seeds stay free: they show the forest photo until one is painted (CropPhotoJob).
  # Kept if it's already there (demo:reset on Heroku), with the new demo gardener as its suggester.
  def seed_ai_crop(suggested_by:, region:, local:, **attributes)
    crop = Crop.find_by(name: attributes[:name]) ||
           Crop.create!(attributes.merge(source: "ai", status: "approved", suggested_by: suggested_by))
    crop.update!(suggested_by: suggested_by, status: "approved")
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
