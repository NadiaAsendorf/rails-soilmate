# How many days each crop lasts without water (away mode, TripPrep): a grown plant in a pot,
# watered deeply the evening before, in warm summer weather. Rough beginner guides from container
# growing advice, rounded: thirsty fruiting crops and quick trays 1–2 days, salads and soft herbs
# 2–3, roots and beans 3–4, garlic 7, Mediterranean herbs (thyme, rosemary, oregano) 8–10.
# TripPrep doubles it in the ground, triples it in the cold months and halves it for seedlings.
# Keys match CROP_CATALOG names (spec/seeds checks every crop has one).
CROP_DRY_DAYS = {
  "Basil" => 3, "Parsley" => 3, "Chives" => 4, "Mint" => 3, "Coriander" => 2, "Dill" => 3,
  "Thyme" => 10, "Rosemary" => 10, "Oregano" => 8,
  "Lettuce" => 2, "Rocket" => 2, "Baby Spinach" => 2, "Kale" => 3, "Swiss Chard" => 3, "Pak Choi" => 2,
  "Radish" => 3, "Carrot" => 4, "Beetroot" => 4, "Potato (grow bag)" => 3, "Spring Onion" => 4, "Garlic" => 7,
  "Bush Beans" => 3, "Climbing Beans" => 3, "Broad Beans" => 4, "Sugar Snap Peas" => 3,
  "Cherry Tomato" => 2, "Chilli Pepper" => 4, "Sweet Pepper" => 3, "Courgette" => 2, "Snack Cucumber" => 2,
  "Aubergine" => 3, "Strawberries" => 3,
  "Blueberries" => 3, "Raspberries" => 4, "Rhubarb" => 5, "Sweetcorn" => 4,
  "Garden Cress" => 1, "Microgreens" => 1, "Pea Shoots" => 1, "Oyster Mushrooms" => 2
}.freeze
