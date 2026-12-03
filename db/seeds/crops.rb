# The crop catalog: balcony-friendly crops Soilmate can plan with.
#
# These are rough guides for beginners, not measurements. Where the numbers come from:
# - sow_from_month / sow_to_month: when to sow or plant out young plants, for the
#   NORTHERN hemisphere outside the tropics. GrowingSeason flips them for the
#   southern hemisphere and ignores them in the tropics. nil = any time (indoors).
# - days_to_harvest: from sowing/planting out to the first harvest.
# - sun_hours_min: direct sun per day the crop needs to do well.
# - min_temp_c / max_temp_c: below / above this the crop suffers (frost, bolting, heat
#   stress). Used for weather alerts.
# - yield_g_per_m2: typical harvest in containers or a raised bed for ONE season.
# - price_cents_per_kg: typical German supermarket price (2025/26), e.g. basil
#   at about €2 per 50 g = €40/kg.
# - co2_g_per_kg: greenhouse gas footprint of the shop-bought equivalent, from the
#   food category averages of Poore & Nemecek (2018), published by Our World in Data
#   (tomatoes 2.1 kg, berries 1.5 kg, peas 1.0 kg, other vegetables about 0.5 kg,
#   root vegetables 0.4 kg CO₂e per kg). Growing at home has a small footprint too,
#   so treat this as the most you could save.
# - min_depth_cm: how deep the soil must be for the roots (container growing guides,
#   rounded): microgreens 5, most herbs and salads 15, carrots and tomatoes 30,
#   potatoes and courgettes 40. CropFinder compares it with the space's soil depth.
# - spacing_cm: distance between two plants in pots and beds (square spacing, as on
#   seed packets for container growing). Microgreens and cress: 1 = sown thickly.
# - start_with: seeds, young_plants (buy them at a garden centre: slow or fussy from
#   seed, e.g. tomatoes, peppers, rosemary), cloves (garlic) or seed_potatoes.
# - seeds_per_packet: typical number of seeds in a small packet (cloves per bulb for
#   garlic). PlantingQuantity uses these three to say how much to buy and sow.
# - perennial: comes back and gives a harvest every year (berries, rhubarb, most herbs).
#   Rhubarb is not picked in its first year, hence the 365 days to harvest.
# - garden_only: needs real ground or a big bed (CropFinder offers it only in a garden,
#   an allotment, or a raised bed / ground bed).
# - Oyster Mushrooms come as a grow kit (a box of straw with mushroom spawn): no sun,
#   any month, indoors. yield_g_per_m2 is per kit footprint (about 1 kg from a 30 × 40 cm box).
# - max_area_m2: the most area a plan gives the crop (tray crops and mushroom kits: 0.25 m²,
#   about two seed trays or kits). Crop#fit_area applies it when a plan is built.
# - plastic_g_per_kg: typical shop packaging per kg (estimate): herbs in sleeves and
#   salad bags use a lot, loose roots almost none.
CROP_CATALOG = [
  # --- Herbs ---
  { name: "Basil", category: "herb", min_depth_cm: 15, spacing_cm: 20, start_with: "seeds", seeds_per_packet: 300, sun_hours_min: 5, sow_from_month: 4, sow_to_month: 7, days_to_harvest: 50,
    min_temp_c: 10, max_temp_c: 35, yield_g_per_m2: 1000, price_cents_per_kg: 4000, co2_g_per_kg: 500, plastic_g_per_kg: 150 },
  { name: "Parsley", category: "herb", min_depth_cm: 20, spacing_cm: 15, start_with: "seeds", seeds_per_packet: 400, sun_hours_min: 3, sow_from_month: 3, sow_to_month: 8, days_to_harvest: 70,
    min_temp_c: -5, max_temp_c: 30, yield_g_per_m2: 1200, price_cents_per_kg: 2000, co2_g_per_kg: 500, plastic_g_per_kg: 150 },
  { name: "Chives", category: "herb", perennial: true, min_depth_cm: 15, spacing_cm: 10, start_with: "seeds", seeds_per_packet: 400, sun_hours_min: 3, sow_from_month: 3, sow_to_month: 9, days_to_harvest: 60,
    min_temp_c: -10, max_temp_c: 30, yield_g_per_m2: 1000, price_cents_per_kg: 4000, co2_g_per_kg: 500, plastic_g_per_kg: 150 },
  { name: "Mint", category: "herb", perennial: true, min_depth_cm: 15, spacing_cm: 30, start_with: "young_plants", sun_hours_min: 3, sow_from_month: 3, sow_to_month: 9, days_to_harvest: 60,
    min_temp_c: -10, max_temp_c: 32, yield_g_per_m2: 1500, price_cents_per_kg: 4000, co2_g_per_kg: 500, plastic_g_per_kg: 150 },
  { name: "Coriander", category: "herb", min_depth_cm: 20, spacing_cm: 10, start_with: "seeds", seeds_per_packet: 200, sun_hours_min: 3, sow_from_month: 4, sow_to_month: 9, days_to_harvest: 45,
    min_temp_c: 0, max_temp_c: 28, yield_g_per_m2: 700, price_cents_per_kg: 4000, co2_g_per_kg: 500, plastic_g_per_kg: 150 },
  { name: "Dill", category: "herb", min_depth_cm: 25, spacing_cm: 15, start_with: "seeds", seeds_per_packet: 300, sun_hours_min: 4, sow_from_month: 4, sow_to_month: 8, days_to_harvest: 50,
    min_temp_c: 0, max_temp_c: 30, yield_g_per_m2: 700, price_cents_per_kg: 3000, co2_g_per_kg: 500, plastic_g_per_kg: 150 },
  { name: "Thyme", category: "herb", perennial: true, min_depth_cm: 15, spacing_cm: 20, start_with: "young_plants", sun_hours_min: 6, sow_from_month: 4, sow_to_month: 9, days_to_harvest: 90,
    min_temp_c: -10, max_temp_c: 35, yield_g_per_m2: 300, price_cents_per_kg: 6000, co2_g_per_kg: 500, plastic_g_per_kg: 150 },
  { name: "Rosemary", category: "herb", perennial: true, min_depth_cm: 30, spacing_cm: 40, start_with: "young_plants", sun_hours_min: 6, sow_from_month: 4, sow_to_month: 9, days_to_harvest: 120,
    min_temp_c: -5, max_temp_c: 35, yield_g_per_m2: 400, price_cents_per_kg: 5000, co2_g_per_kg: 500, plastic_g_per_kg: 150 },
  { name: "Oregano", category: "herb", perennial: true, min_depth_cm: 15, spacing_cm: 25, start_with: "young_plants", sun_hours_min: 6, sow_from_month: 4, sow_to_month: 9, days_to_harvest: 80,
    min_temp_c: -10, max_temp_c: 35, yield_g_per_m2: 400, price_cents_per_kg: 6000, co2_g_per_kg: 500, plastic_g_per_kg: 150 },

  # --- Salads and leafy greens ---
  { name: "Lettuce", category: "leafy", min_depth_cm: 15, spacing_cm: 25, start_with: "seeds", seeds_per_packet: 500, sun_hours_min: 3, sow_from_month: 3, sow_to_month: 9, days_to_harvest: 45,
    min_temp_c: 0, max_temp_c: 26, yield_g_per_m2: 2500, price_cents_per_kg: 400, co2_g_per_kg: 500, plastic_g_per_kg: 20 },
  { name: "Rocket", category: "leafy", min_depth_cm: 15, spacing_cm: 5, start_with: "seeds", seeds_per_packet: 500, sun_hours_min: 3, sow_from_month: 3, sow_to_month: 9, days_to_harvest: 30,
    min_temp_c: -2, max_temp_c: 26, yield_g_per_m2: 1500, price_cents_per_kg: 1600, co2_g_per_kg: 500, plastic_g_per_kg: 60 },
  { name: "Baby Spinach", category: "leafy", min_depth_cm: 15, spacing_cm: 7, start_with: "seeds", seeds_per_packet: 200, sun_hours_min: 3, sow_from_month: 3, sow_to_month: 9, days_to_harvest: 40,
    min_temp_c: -5, max_temp_c: 24, yield_g_per_m2: 1500, price_cents_per_kg: 1000, co2_g_per_kg: 500, plastic_g_per_kg: 60 },
  { name: "Swiss Chard", category: "leafy", min_depth_cm: 25, spacing_cm: 25, start_with: "seeds", seeds_per_packet: 100, sun_hours_min: 3, sow_from_month: 4, sow_to_month: 8, days_to_harvest: 55,
    min_temp_c: -3, max_temp_c: 30, yield_g_per_m2: 3000, price_cents_per_kg: 600, co2_g_per_kg: 500, plastic_g_per_kg: 20 },
  { name: "Kale", category: "leafy", min_depth_cm: 30, spacing_cm: 35, start_with: "seeds", seeds_per_packet: 200, sun_hours_min: 4, sow_from_month: 3, sow_to_month: 8, days_to_harvest: 60,
    min_temp_c: -10, max_temp_c: 28, yield_g_per_m2: 2500, price_cents_per_kg: 600, co2_g_per_kg: 500, plastic_g_per_kg: 40 },
  { name: "Pak Choi", category: "leafy", min_depth_cm: 20, spacing_cm: 20, start_with: "seeds", seeds_per_packet: 300, sun_hours_min: 3, sow_from_month: 4, sow_to_month: 9, days_to_harvest: 45,
    min_temp_c: 0, max_temp_c: 27, yield_g_per_m2: 2500, price_cents_per_kg: 600, co2_g_per_kg: 500, plastic_g_per_kg: 20 },
  { name: "Microgreens", category: "leafy", max_area_m2: 0.25, min_depth_cm: 5, spacing_cm: 1, start_with: "seeds", seeds_per_packet: 5000, sun_hours_min: 2, sow_from_month: nil, sow_to_month: nil, days_to_harvest: 12,
    min_temp_c: 10, max_temp_c: 30, yield_g_per_m2: 1000, price_cents_per_kg: 6000, co2_g_per_kg: 500, plastic_g_per_kg: 200 },
  { name: "Garden Cress", category: "leafy", max_area_m2: 0.25, min_depth_cm: 5, spacing_cm: 1, start_with: "seeds", seeds_per_packet: 3000, sun_hours_min: 2, sow_from_month: nil, sow_to_month: nil, days_to_harvest: 10,
    min_temp_c: 5, max_temp_c: 28, yield_g_per_m2: 800, price_cents_per_kg: 4000, co2_g_per_kg: 500, plastic_g_per_kg: 100 },
  { name: "Pea Shoots", category: "leafy", max_area_m2: 0.25, min_depth_cm: 5, spacing_cm: 2, start_with: "seeds", seeds_per_packet: 400, sun_hours_min: 2, sow_from_month: nil, sow_to_month: nil, days_to_harvest: 21,
    min_temp_c: 5, max_temp_c: 26, yield_g_per_m2: 1000, price_cents_per_kg: 4000, co2_g_per_kg: 1000, plastic_g_per_kg: 150 },

  # --- Roots, onions and pods ---
  { name: "Radish", category: "veg", min_depth_cm: 15, spacing_cm: 5, start_with: "seeds", seeds_per_packet: 300, sun_hours_min: 4, sow_from_month: 3, sow_to_month: 9, days_to_harvest: 28,
    min_temp_c: -2, max_temp_c: 26, yield_g_per_m2: 1500, price_cents_per_kg: 400, co2_g_per_kg: 400, plastic_g_per_kg: 5 },
  { name: "Carrot", category: "veg", min_depth_cm: 30, spacing_cm: 5, start_with: "seeds", seeds_per_packet: 1000, sun_hours_min: 5, sow_from_month: 3, sow_to_month: 7, days_to_harvest: 75,
    min_temp_c: -3, max_temp_c: 30, yield_g_per_m2: 3000, price_cents_per_kg: 200, co2_g_per_kg: 400, plastic_g_per_kg: 10 },
  { name: "Beetroot", category: "veg", min_depth_cm: 25, spacing_cm: 10, start_with: "seeds", seeds_per_packet: 100, sun_hours_min: 4, sow_from_month: 4, sow_to_month: 7, days_to_harvest: 60,
    min_temp_c: -3, max_temp_c: 30, yield_g_per_m2: 2500, price_cents_per_kg: 250, co2_g_per_kg: 400, plastic_g_per_kg: 10 },
  { name: "Spring Onion", category: "veg", min_depth_cm: 15, spacing_cm: 3, start_with: "seeds", seeds_per_packet: 400, sun_hours_min: 4, sow_from_month: 3, sow_to_month: 8, days_to_harvest: 60,
    min_temp_c: -5, max_temp_c: 30, yield_g_per_m2: 2000, price_cents_per_kg: 600, co2_g_per_kg: 500, plastic_g_per_kg: 5 },
  { name: "Garlic", category: "veg", min_depth_cm: 20, spacing_cm: 15, start_with: "cloves", seeds_per_packet: 10, sun_hours_min: 6, sow_from_month: 10, sow_to_month: 3, days_to_harvest: 240,
    min_temp_c: -15, max_temp_c: 30, yield_g_per_m2: 800, price_cents_per_kg: 800, co2_g_per_kg: 500, plastic_g_per_kg: 10 },
  { name: "Potato (grow bag)", category: "veg", min_depth_cm: 40, spacing_cm: 30, start_with: "seed_potatoes", sun_hours_min: 5, sow_from_month: 3, sow_to_month: 5, days_to_harvest: 90,
    min_temp_c: 2, max_temp_c: 28, yield_g_per_m2: 4000, price_cents_per_kg: 150, co2_g_per_kg: 500, plastic_g_per_kg: 10 },
  { name: "Bush Beans", category: "veg", min_depth_cm: 20, spacing_cm: 15, start_with: "seeds", seeds_per_packet: 50, sun_hours_min: 5, sow_from_month: 5, sow_to_month: 7, days_to_harvest: 60,
    min_temp_c: 10, max_temp_c: 32, yield_g_per_m2: 1500, price_cents_per_kg: 800, co2_g_per_kg: 500, plastic_g_per_kg: 40 },
  { name: "Climbing Beans", category: "veg", min_depth_cm: 30, spacing_cm: 20, start_with: "seeds", seeds_per_packet: 40, sun_hours_min: 5, sow_from_month: 5, sow_to_month: 6, days_to_harvest: 70,
    min_temp_c: 10, max_temp_c: 32, yield_g_per_m2: 3000, price_cents_per_kg: 800, co2_g_per_kg: 500, plastic_g_per_kg: 40 },
  { name: "Sugar Snap Peas", category: "veg", min_depth_cm: 25, spacing_cm: 7, start_with: "seeds", seeds_per_packet: 80, sun_hours_min: 5, sow_from_month: 3, sow_to_month: 6, days_to_harvest: 65,
    min_temp_c: -2, max_temp_c: 26, yield_g_per_m2: 1200, price_cents_per_kg: 1400, co2_g_per_kg: 1000, plastic_g_per_kg: 60 },
  { name: "Broad Beans", category: "veg", min_depth_cm: 30, spacing_cm: 20, start_with: "seeds", seeds_per_packet: 25, sun_hours_min: 5, sow_from_month: 2, sow_to_month: 5, days_to_harvest: 90,
    min_temp_c: -8, max_temp_c: 26, yield_g_per_m2: 1500, price_cents_per_kg: 600, co2_g_per_kg: 1000, plastic_g_per_kg: 40 },

  # --- Fruiting crops (need the most sun) ---
  { name: "Cherry Tomato", category: "fruit", min_depth_cm: 30, spacing_cm: 50, start_with: "young_plants", sun_hours_min: 6, sow_from_month: 3, sow_to_month: 6, days_to_harvest: 70,
    min_temp_c: 10, max_temp_c: 35, yield_g_per_m2: 4000, price_cents_per_kg: 700, co2_g_per_kg: 2100, plastic_g_per_kg: 60 },
  { name: "Chilli Pepper", category: "fruit", min_depth_cm: 25, spacing_cm: 40, start_with: "young_plants", sun_hours_min: 6, sow_from_month: 3, sow_to_month: 6, days_to_harvest: 90,
    min_temp_c: 12, max_temp_c: 35, yield_g_per_m2: 1200, price_cents_per_kg: 1500, co2_g_per_kg: 500, plastic_g_per_kg: 60 },
  { name: "Sweet Pepper", category: "fruit", min_depth_cm: 30, spacing_cm: 45, start_with: "young_plants", sun_hours_min: 6, sow_from_month: 3, sow_to_month: 6, days_to_harvest: 90,
    min_temp_c: 12, max_temp_c: 35, yield_g_per_m2: 2000, price_cents_per_kg: 500, co2_g_per_kg: 500, plastic_g_per_kg: 20 },
  { name: "Courgette", category: "fruit", min_depth_cm: 40, spacing_cm: 80, start_with: "seeds", seeds_per_packet: 10, sun_hours_min: 6, sow_from_month: 5, sow_to_month: 6, days_to_harvest: 55,
    min_temp_c: 10, max_temp_c: 35, yield_g_per_m2: 5000, price_cents_per_kg: 300, co2_g_per_kg: 500, plastic_g_per_kg: 10 },
  { name: "Snack Cucumber", category: "fruit", min_depth_cm: 30, spacing_cm: 50, start_with: "seeds", seeds_per_packet: 8, sun_hours_min: 6, sow_from_month: 5, sow_to_month: 6, days_to_harvest: 60,
    min_temp_c: 12, max_temp_c: 35, yield_g_per_m2: 4000, price_cents_per_kg: 600, co2_g_per_kg: 500, plastic_g_per_kg: 10 },
  { name: "Aubergine", category: "fruit", min_depth_cm: 30, spacing_cm: 50, start_with: "young_plants", sun_hours_min: 6, sow_from_month: 4, sow_to_month: 6, days_to_harvest: 100,
    min_temp_c: 12, max_temp_c: 35, yield_g_per_m2: 2500, price_cents_per_kg: 400, co2_g_per_kg: 500, plastic_g_per_kg: 5 },
  { name: "Strawberries", category: "fruit", perennial: true, min_depth_cm: 15, spacing_cm: 30, start_with: "young_plants", sun_hours_min: 5, sow_from_month: 4, sow_to_month: 9, days_to_harvest: 90,
    min_temp_c: -10, max_temp_c: 32, yield_g_per_m2: 800, price_cents_per_kg: 800, co2_g_per_kg: 1500, plastic_g_per_kg: 40 },
  # --- Grow once, harvest for years (perennials) and garden crops ---
  { name: "Blueberries", category: "fruit", perennial: true, min_depth_cm: 40, spacing_cm: 60, start_with: "young_plants", sun_hours_min: 6, sow_from_month: 10, sow_to_month: 4, days_to_harvest: 150,
    min_temp_c: -20, max_temp_c: 32, yield_g_per_m2: 2500, price_cents_per_kg: 1500, co2_g_per_kg: 1500, plastic_g_per_kg: 60 },
  { name: "Raspberries", category: "fruit", perennial: true, garden_only: true, min_depth_cm: 40, spacing_cm: 40, start_with: "young_plants", sun_hours_min: 5, sow_from_month: 10, sow_to_month: 3, days_to_harvest: 150,
    min_temp_c: -20, max_temp_c: 30, yield_g_per_m2: 3000, price_cents_per_kg: 2000, co2_g_per_kg: 1500, plastic_g_per_kg: 60 },
  { name: "Rhubarb", category: "veg", perennial: true, garden_only: true, min_depth_cm: 50, spacing_cm: 90, start_with: "young_plants", sun_hours_min: 4, sow_from_month: 10, sow_to_month: 3, days_to_harvest: 365,
    min_temp_c: -20, max_temp_c: 30, yield_g_per_m2: 4000, price_cents_per_kg: 400, co2_g_per_kg: 500, plastic_g_per_kg: 20 },
  { name: "Sweetcorn", category: "veg", garden_only: true, min_depth_cm: 40, spacing_cm: 35, start_with: "seeds", seeds_per_packet: 30, sun_hours_min: 7, sow_from_month: 5, sow_to_month: 6, days_to_harvest: 90,
    min_temp_c: 10, max_temp_c: 35, yield_g_per_m2: 1500, price_cents_per_kg: 300, co2_g_per_kg: 500, plastic_g_per_kg: 30 },
  { name: "Oyster Mushrooms", category: "veg", max_area_m2: 0.25, min_depth_cm: 5, spacing_cm: 30, start_with: "grow_kit", sun_hours_min: 0, sow_from_month: nil, sow_to_month: nil, days_to_harvest: 21,
    min_temp_c: 10, max_temp_c: 25, yield_g_per_m2: 8000, price_cents_per_kg: 1500, co2_g_per_kg: 1000, plastic_g_per_kg: 60 }
].freeze
