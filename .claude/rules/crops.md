---
paths:
  - "app/models/{crop,crop_region,region,crop_suggestion}.rb"
  - "app/services/{crop_*,growing_season,indoor_advice,planting_quantity}.rb"
  - "app/controllers/crop_reviews_controller.rb"
  - "app/views/components/_crop_review.html.erb"
  - "app/assets/images/crops/**"
  - "app/assets/images/garden/**"
  - "app/helpers/garden_plants_helper.rb"
  - "db/seeds.rb"
  - "db/seeds/**"
  - "spec/models/{crop,crop_region,region,crop_suggestion}_spec.rb"
  - "spec/services/{crop_*,growing_season,indoor_advice,planting_quantity}_spec.rb"
  - "spec/seeds/**"
---
# Crops, regions, crops the AI adds, photos

Loaded only when working on the files above (see the rules index in CLAUDE.md).

- **Crop** is shared reference data seeded once from `db/seeds/crops.rb` (40 crops: balcony crops plus perennials and garden crops; the file header explains each column and its source). `perennial` crops come back every year (berries, rhubarb, most herbs: shown on the planting page and named in the AI prompts); `garden_only` crops (sweetcorn, raspberries, rhubarb) are offered only in a garden, an allotment, or a raised bed / ground bed; Oyster Mushrooms are a `grow_kit` (no sun, any month, fits a windowsill). Sowing months are the *northern-hemisphere* planting window (sowing or planting out); `nil` = any time (windowsill crops). `GrowingSeason.new(latitude:, date:)` decides what's plantable now: as stored in the north, shifted six months in the south, and month-free in the tropics (|latitude| < 23.5°). `CropFinder` uses it, and `SoilmateContext` passes its description to the AI. Impact numbers are rough per-season estimates: label them "this season" with "≈", and show `plans/_estimates_note` where they appear. **Planting** is one user's instance of a crop within a plan. Don't merge them.

- **Regions and crops the AI adds (anywhere in the world)**: a `Region` is a country by ISO code (`BR`, `DE`, `JP`), created the first time a space there appears (`Region.for_code`). A space gets it from the city drop list (hidden `country_code` / `country_name`, `Space#country_code` virtual attributes) or from `CityLocator` when the city is typed by hand; `SoilmateContext` names the country. `CropRegion` holds how a crop grows in one region: **local** planting months (no hemisphere shift), days to harvest and a local tip; `GrowingSeason.new(latitude:, date:, region:)` uses those months when they exist, else the catalog months as above. In planning chats the AI may add up to 2 crops people grow in that country that aren't in the catalog (`new_crops`, at most `PlanningInstructions::MAX_AI_ADDED_CROPS`, shape `CropSuggestion::SCHEMA`; `PlanProposal` keeps them apart; `CropSuggestion` checks every value against ranges and drops a name we already have, e.g. cebolinha = Chives). They stay in `messages.proposal["new_crops"]` (shown as coral "New" pills) until the plan is approved; then `CropCreator` saves the crop (`source: "ai"`, `status: "pending"`, `suggested_by`, CO₂/plastic borrowed from catalog crops of the same category) plus its `CropRegion`, and `CropPhotoJob` → `CropPhotoPainter` paints a photo with `RubyLLM.paint` (Active Storage `Crop#photo`; `AI_IMAGE_MODEL`, default `dall-e-3`; same OpenAI key and bill; `crop_photo` prefers asset files, then this photo, then the forest). `Crop.offered_for(space)` decides what `CropFinder` / `CropChoices` see: approved catalog crops everywhere, approved AI crops only in their regions, a pending one only for the gardener who added it, rejected never. **Review**: `users.admin` (none in the seeds: set it by hand); while AI crops are pending, admins get a dialog on every page (`components/crop_review`, `crops_to_review` in ApplicationController, `modal_controller.js`) with Approve / Reject (`PATCH /crop_reviews/:id`, `CropPolicy#review?`) and Later (`POST /crop_reviews/later`: hidden until the next log in). Admins also get a terracotta "Admin review" notification (`NotificationFeed.new(plans, admin: true)`, kind `:crops_to_review`) that reopens the dialog (`root_path(review_crops: 1)`, even after Later).

- **How much to plant**: crops have `spacing_cm`, `start_with` (seeds / young_plants / cloves / seed_potatoes, enum with prefix) and `seeds_per_packet`. `PlantingQuantity.new(planting).call` turns the planting's area into plants, seeds and packets plus a beginner sentence; the planting page shows it ("How much to plant") and `CareTaskRules` puts it in the sow / plant-out task.

- **Live garden drawings**: every catalog crop has a plant family drawing in the live garden (`GardenPlantsHelper::CROP_FAMILIES`, SVGs in `app/assets/images/garden/`; a spec checks all 40 seeded crops). Crops the AI adds later aren't in that list and use the `generic` family, so they always get a drawing too.
- **Crop photos**: `app/assets/images/crops/<crop-name-parameterized>.jpg` (`.jpeg`, `.png`, `.webp` also work; see the README there); `crop_photo(crop)` falls back to the forest photo. Stage pills use `stage_pill` / `stage_label` / `stage_variant` (seedling outline, growing green, fruiting amber, ready coral (spark), done dark).

- **Indoors in winter**: `IndoorAdvice.new(planting, today:).call` returns `{ short:, text: }` when a tray crop (no sowing months) is on an outdoor space and `GrowingSeason#cold?` (Nov–Mar in the north, shifted in the south, never in the tropics). The planting page shows it as a pill and a "Grow it indoors for now" card (`PlantingOverview` `indoors:`), the sow task gets a "Bring it indoors" step, and `SoilmateContext` tells the AI.
