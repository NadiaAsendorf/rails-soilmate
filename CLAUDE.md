# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project

Soilmate is a Le Wagon bootcamp project (generated from `lewagon/rails-templates`, Devise flavour): an AI growing assistant for urban beginners with a balcony, terrace or small garden. Users describe their space, get an AI-generated growing plan (crops + daily care tasks with step-by-step guides), log harvests and see their impact (kg harvested, CO₂, money and plastic saved).

Stack: Ruby 3.3.5, Rails 8.1, PostgreSQL, Devise, Bootstrap 5 + SCSS via Sprockets/sassc (not cssbundling), Importmap + Turbo + Stimulus, simple_form, Solid Queue/Cache/Cable. Env vars are loaded from `.env` via dotenv-rails.

## Commands

```bash
bin/setup                       # install gems, prepare DB
bin/dev                         # rails server (no separate CSS/JS watcher needed)
bin/rails db:migrate
bin/rails db:seed
bundle exec rspec                                # all specs
bundle exec rspec spec/models/task_spec.rb       # one file
bundle exec rspec spec/models/task_spec.rb:12    # one example by line
bin/rubocop                     # lint (.rubocop.yml excludes db/, config/, bin/; spec blocks may be long)
bin/ci                          # full CI pipeline defined in config/ci.rb (rubocop, audits, brakeman, rspec, seeds)
```

CI also runs `RAILS_ENV=test bin/rails db:seed:replant`, so `db/seeds.rb` must be idempotent and run cleanly on an empty DB.

**Testing setup**: RSpec (`spec/`) with FactoryBot (`spec/factories/`, one factory per model, call `build(:task)` / `create(:task)` directly) and shoulda-matchers for one-line association/validation/enum specs. Shared config lives in `spec/support/`. `bin/rails generate model ...` creates a spec stub, no fixtures. In `define_enum_for(...).with_default(...)` pass the default as a string (`"pending"`), because enums are string-backed. Every model spec starts with a "has a valid factory" example, so keep factories valid when adding required columns.

## How we work

- **TDD for every feature.** Write a failing model or unit spec first (RSpec, under `spec/`), make it pass, then refactor. Each model's validations, enums, associations and any calculation method (e.g. impact maths) get specs; service objects get unit specs.
- **Single responsibility and separation of concerns.** Controllers stay thin (load records, call one thing, render or redirect). Domain rules live on models. Multi-step work or anything calling an external service (AI plan generation, Open-Meteo weather) goes in a plain Ruby service object in `app/services/` with one public method, e.g. `PlanGenerator.new(space).call`. Views don't run queries or calculations.
- **Readable for beginners.** This is a bootcamp team: prefer clear names and plain Ruby over clever metaprogramming, short methods, and standard Rails patterns over custom abstractions. Add a short comment where the *why* isn't obvious.
- **Frontend: the Forest Glass design system.** All UI must follow the approved Forest Glass design (photo hero with glass stats, light sheet, white rounded cards, deep green `#1F4D33` actions, lime `#B9F26B` highlights, dark floating tab bar, Manrope). Read `docs/design-system.md` before building or changing any view, and check `/styleguide` (dev only) for what already exists. The app is responsive: phone styles are the default and must not change; tablet (640px+) and laptop (1024px+) layer on top with `min-width` queries using `$sm-bp-tablet` / `$sm-bp-wide`, and screens with a summary plus a list use `.sm-split` (see "Responsive layout" in the design doc).
  - **Reuse components first**: partials in `app/views/components/` and helpers in `app/helpers/ui_helper.rb` (`sm_icon`, `sm_pill`, `sm_progress`, `sm_avatar`). Don't re-create a card, pill, button, hero or task row with new markup.
  - **Tokens only**: no hard-coded hex colours, radii, shadows or font sizes in SCSS or inline styles. Use the CSS variables in `app/assets/stylesheets/config/_tokens.scss`, and add a token there if one is missing.
  - **New pattern used 3+ times = new component**: SCSS in `components/` (BEM with `sm-` prefix, imported in `components/_index.scss`), a partial whose header comment lists its locals, and a demo on `app/views/pages/styleguide.html.erb`.
  - Partials take plain values, not models, and do no queries or calculations. Bootstrap stays loaded and its variables are mapped to the palette, so forms (simple_form) and Bootstrap layout utilities are fine. New visual UI uses `sm-` components.
- **JavaScript: Stimulus only** (controllers in `app/javascript/controllers/`, loaded via importmap). No inline `<script>` tags or jQuery. Add npm packages with `bin/importmap pin`.

## Conventions

- **Never read or print `.env`** (it holds API keys). Reading it is blocked in `.claude/settings.json`; to learn which variables exist, ask the user or look at how the code uses `ENV[...]`.

- **Auth is on by default**: `ApplicationController` has `before_action :authenticate_user!`. Public pages must `skip_before_action :authenticate_user!` (see `PagesController`).
- **Authorization with Pundit**: every controller action must call `authorize record` (index actions use `policy_scope(Model)` instead); `verify_authorized` / `verify_policy_scoped` raise if you forget. Devise and `pages` controllers are skipped. One policy per model in `app/policies/`, ownership checked through the space (`record.space.user == user`). Unauthorized requests redirect to root with an alert. Each policy gets a spec in `spec/policies/` using `permissions :show? do ... end`.
- **Routes for all MVP features are already defined** in `config/routes.rb` (some controllers don't exist yet). Plans are created under a space (`/spaces/:space_id/plans/new`); everything else about a plan is shallow (`/plans/:id`).
- **Two ways to create a plan, sharing the same building blocks**: `CropFinder` (which crops *can* grow: sun, soil depth vs `crops.min_depth_cm`, sowing season; a windowsill gets herbs and leafy greens in any month) and `PlanBuilder` (saves plan + plantings + first-week tasks + `PlanEstimates`).
  - *Plan with Soilmate* (main path): `POST /spaces/:id/planning_chats` creates a `planning` chat; `PlanProposer.new(chat).call(text)` proposes or refines a plan and stores it as JSON in `messages.proposal` (`{ "title", "summary", "crops" => [{ "crop_id", "name", "area_m2" }] }`). Only candidate crops are kept; areas that don't fit the space are split evenly; without AI it proposes a rule-based plan. `POST /messages/:id/approval` → `ProposalApproval` builds the plan from that exact proposal and sets `chat.plan`.
  - *Quick plan*: `PlanGenerator.new(space).call` (one click; `AiCropPicker` or rules).
  - Plan creation must always work without AI.
- **AI (ruby_llm, OpenAI)**: configured in `config/initializers/ruby_llm.rb` from `OPENAI_API_KEY` (and optional `AI_MODEL`) in `.env`. Describe the user with `SoilmateContext.new(space).to_prompt` in every prompt. Ask for structured answers with `with_schema(...)` and read `response.parsed`; only accept values that match our own records (e.g. seeded crop names). Rescue `RubyLLM::Error`, `RubyLLM::ConfigurationError`, `RubyLLM::ModelNotFoundError` and `JSON::ParserError` and fall back gracefully. Specs never call the real AI: `spec/support/ai.rb` makes `RubyLLM.chat` raise; AI specs stub it with a fake chat (see `spec/services/ai_crop_picker_spec.rb`). Impact estimates are always calculated by `PlanEstimates.new(plan).call`, whoever picked the crops. Format grams/cents in views with `grams_as_kg` / `cents_as_euros` (`ImpactHelper`).
- **Never edit migrations already merged to main** — teammates have run them. Add a new migration instead.
- **Fixed-value columns are string-backed enums with validation**, e.g. `enum :status, { pending: "pending", done: "done" }, default: "pending", validate: true`. The DB column stays a readable string. Use `validate: { allow_nil: true }` for optional ones. `Crop.category` uses an inclusion check against `Crop::CATEGORIES` instead, since crops are seeded.
- **Units are integers in the smallest unit**: grams (`weight_g`, `*_g_per_kg`) and cents (`*_cents`). Convert to kg/€ only in views. Areas and sun hours are decimals.

## Domain model

```
User ──< Space ──< Plan ──< Planting >── Crop (seeded catalog)
                     │         │
                     └──< Task ┘ (planting optional)     Planting ──< Harvest
                           └──< GuideStep (ordered by position)
User ──< Chat ──< Message (role: user / assistant; proposal JSON in planning chats)
           ├── kind: question (planting optional) or planning (space required)
           └── plan (set when a planning proposal is approved)
```

- **Chat** is our own simple model (not ruby_llm's `acts_as_chat`, whose generator adds ~9 tables we don't need). `ChatReply.new(chat).call(text)` saves the question, replays the history with `add_message`, asks the AI with `ChatInstructions` as system prompt, and saves the answer; on any AI problem it returns an unsaved apology. Answers are plain text (no Markdown) and appended with Turbo Streams (`messages/create.turbo_stream.erb`). One chat per planting: asking about the same crop reopens it. In planning chats `MessagesController` answers with `PlanProposer` instead of `ChatReply`.

- **User** holds personal AI context (food preferences, weekly minutes, care style, household size). **Space** holds the physical context (kind incl. `windowsill` = indoors and `allotment`, area, sun, orientation, city + lat/lng for weather) and the optional set-up: `growing_method` (pots, railing boxes, grow bags, raised bed, in the ground, vertical), `soil_depth` (shallow/medium/deep, `Space#soil_depth_cm`), `covered` (boolean, nil = not sure), `wind`, `water_access`, plus an optional `photo` (Active Storage; AI analysis comes later). Friendly labels for these choices live in `SpacesHelper#space_choices`; `SoilmateContext` describes the set-up for the AI. The space form asks everything; onboarding step 4 only kind + growing method. The upload box is `components/_photo_upload`. A user can have several spaces; `user.plans` goes `through: :spaces`, and a plan's user is `plan.space.user` (plans have no `user_id`).
- **Crop** is shared reference data seeded once from `db/seeds/crops.rb` (35 balcony crops; the file header explains each column and its source). Sowing months are the *northern-hemisphere* planting window (sowing or planting out); `nil` = any time (windowsill crops). `GrowingSeason.new(latitude:, date:)` decides what's plantable now: as stored in the north, shifted six months in the south, and month-free in the tropics (|latitude| < 23.5°). `CropFinder` uses it, and `SoilmateContext` passes its description to the AI. Impact numbers are rough per-season estimates: label them "this season" with "≈", and show `plans/_estimates_note` where they appear. **Planting** is one user's instance of a crop within a plan. Don't merge them.
- **Current space**: `current_space` is the space the user last opened (`session[:space_id]`, set by `spaces#show` and `spaces#create`), or else their first. The tab bar and `current_plan` follow it. **Several spaces never hide information behind a switch**: Today shows the tasks of every space's active plan (`active_plans`, current space first; `TodayOverview` groups them by space and names the space of each ripe crop), the bell checks all of them, and My Space shows every space (see below). Task cards look the same on Today and the planting page: `render "components/task_card", **task_card_locals(task)` (`TasksHelper`): colour-coded kind label (watering blue, care green, maintenance grey, weather amber), the crop tag links to its planting page, and the guide folds open inside the card. My Space lists the other spaces and "Add a space"; spaces can be edited (`spaces#edit/update`, shared `spaces/_form`).
- **One active plan per space**: a model validation plus a partial unique index (`index_plans_one_active_per_space`). `PlanBuilder` archives the space's current active plan when it creates a new one (Quick plan and approvals), so screens can safely use "the" active plan (`current_plan`). Re-activating an old plan is refused while another is active.
- **Impact**: *expected* values are stored on `plans.estimated_*` when the plan is created; *actual* values are computed on the fly from `harvests.weight_g` × the planting's crop factors (`Harvest#money_saved_cents`, `#co2_saved_g`, `#plastic_saved_g`). Don't store derived impact numbers on harvests. `ImpactCalculator.new(plans).call` returns `{ actual:, expected:, all_time: }`: actual vs expected for the active plans, and all-time harvest totals across every plan (archived ones included), so a new plan never erases history.
- **Planting page** (`/plantings/:id`, `PlantingsController`, `PlantingPolicy`): one crop in a plan. Numbers come from `PlantingOverview` (growth %, days left, stage timeline, next tasks, harvested vs expected, sun fit). The timeline steps are buttons that PATCH the planting's stage. Crop guidance texts (`watch_out`, `ready_sign`, `care_tip`) come from `db/seeds/crop_guides.rb`, and the "About" story (`story`) from `db/seeds/crop_stories.rb`. The page reads like an article: facts (incl. expected harvest), compact growth, story and guide, harvest, then next steps in an expandable section. Crop cards everywhere link here.
- **How much to plant**: crops have `spacing_cm`, `start_with` (seeds / young_plants / cloves / seed_potatoes, enum with prefix) and `seeds_per_packet`. `PlantingQuantity.new(planting).call` turns the planting's area into plants, seeds and packets plus a beginner sentence; the planting page shows it ("How much to plant") and `CareTaskRules` puts it in the sow / plant-out task.
- **Crop photos**: `app/assets/images/crops/<crop-name-parameterized>.jpg` (`.jpeg`, `.png`, `.webp` also work; see the README there); `crop_photo(crop)` falls back to the forest photo. Stage pills use `stage_pill` / `stage_label` / `stage_variant` (seedling outline, growing green, fruiting amber, ready lime, done dark).
- **My Space is the home of all spaces and their active plans**: `spaces#show` (data from `MySpaceOverview`, the opened space first) shows each space's crops under its name (small `crop_tile` cards → planting page), and on the side one folded card per space (`spaces/_details`, the opened one unfolded) with its set-up, plan, estimates, Edit space and Edit plan (Edit plan reopens the planning chat the plan was approved in, else `plans#edit`). Top actions: Log harvest, New plan (`new_plan_path`: `plans#pick_space` asks which space when there are several) and Check the weather (`POST /weather_check`, every space with a plan). "Coming up" lists the next tasks of all spaces. `plans#show` redirects an active plan to My Space; archived plans keep their own page. Log harvest uses the lime `sm-btn--pop` everywhere (Today's Ready to pick card, ready crop cards, planting page, Impact); after saving it returns to My Space. The floating AI button takes context via `content_for :ai_planting_id` (the planting page uses it). In planning chats only the newest proposal can be approved; older ones are folded as "Earlier version".
- **Hero rings (glass stats) are only on Today.** Other screens use a short photo hero without rings and put their numbers in cards.
- **Care tasks**: `PlanBuilder` calls `CareTaskPlanner` after saving a plan (outside its transaction). It plans the next 21 days per crop, each task with guide steps: `AiCareTasks` (prompt in `CareTaskInstructions`, fits weekly minutes and care style; every value is validated) or, without AI, `CareTaskRules` (sow, water, tip of the week, problem check, ready check, from the crop guidance). Seeds use `CareTaskPlanner.new(plan, use_ai: false)`.
- **Weather**: `Space` looks up its coordinates from the city on save (`CityLocator`, Open-Meteo geocoding), unless they're given. `WeatherCheckJob` (daily at 4pm in `config/recurring.yml`, production) runs `WeatherCheck` per space with an active plan: `WeatherForecast` (tomorrow's low/high/rain/wind) → `WeatherAlerts` (frost/heat vs the crops' min/max temp, wind ≥ 50 km/h or ≥ 35 on a windy spot, rain ≥ 15 mm unless the space is covered; windowsill spaces and windowsill crops skipped; no duplicates) → `weather_alert` tasks with guide steps. My Space has "Check the weather" (`POST /weather_check` for all spaces with a plan; `POST /spaces/:id/weather_check` for one). All HTTP goes through `OpenMeteo.get_json`; `spec/support/open_meteo.rb` blocks real calls in specs.
- **Tasks** are rows created by plan generation (and later by a weather job, `kind: "weather_alert"`); marking done/skipped is a plain `update` of `status`.

## In progress / planned (not yet in the code)

- The chat answers synchronously in the request; a background job with streaming could come later.
- Controllers not built yet: spaces index/destroy. The Profile page (`profiles#edit`) holds all personal AI context (food, household, weekly minutes, care style). Built for the three tab-bar screens: `today#show` (signed-in root), `spaces#show/new/create`, `tasks#show/update`, `harvests#new/create`, `impacts#show`, `profiles#update`. Screen numbers come from `TodayOverview`, `SpaceOverview` and `ImpactReport` in `app/services/`.
- The dev-only `/styleguide` page is the live reference for the Forest Glass components (see `docs/design-system.md`); all new screens use them.
- Later user stories: a task calendar (reads existing `tasks.due_on`), AI reading the space photo for more precise advice (the upload already exists), and notifications for alerts (start from `weather_alert` tasks before adding a separate model).
