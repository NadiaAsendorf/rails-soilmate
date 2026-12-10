---
paths:
  - "app/models/**"
  - "db/**"
  - "spec/models/**"
  - "spec/factories/**"
  - "app/services/{impact_*,plan_estimates}.rb"
---
# Models, user and space data, impact maths

Loaded only when working on the files above (see the rules index in CLAUDE.md).

- **User** holds personal AI context (food preferences, weekly minutes, care style, household size). **Space** holds the physical context (kind incl. `windowsill` = indoors and `allotment`, area, sun, orientation, city + lat/lng for weather) and the optional set-up: `growing_methods` (a list, several at once: pots, railing boxes, grow bags, raised bed, in the ground, vertical; `Space::GROWING_METHODS`, `Space#grows_in?`; empty = not sure), `soil_depth` (shallow/medium/deep, `Space#soil_depth_cm`), `covered` (boolean, nil = not sure), `wind`, `water_access`, plus an optional `photo` (Active Storage; AI analysis comes later). Friendly labels for these choices live in `SpacesHelper#space_choices`; `SoilmateContext` describes the set-up for the AI. The space form asks everything except the photo; onboarding step 4 (the last) only kind + growing method; there is no photo step any more (nothing read the photo; a space that already has one still shows it in its My Space card). A user can have several spaces; `user.plans` goes `through: :spaces`, and a plan's user is `plan.space.user` (plans have no `user_id`).

- **Impact**: *expected* values are stored on `plans.estimated_*` when the plan is created; *actual* values are computed on the fly from `harvests.weight_g` × the planting's crop factors (`Harvest#money_saved_cents`, `#co2_saved_g`, `#plastic_saved_g`). Don't store derived impact numbers on harvests. `ImpactCalculator.new(plans).call` returns `{ actual:, expected:, all_time:, by_space: }`: actual vs expected for the active plans, all-time harvest totals across every plan (archived ones included, so a new plan never erases history), and each active plan's space on its own (`[{ space_name:, actual:, expected: }]`).
