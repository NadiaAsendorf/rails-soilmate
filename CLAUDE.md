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
- **Frontend** follows the Forest Glass design system (`docs/design-system.md`, `/styleguide`), JavaScript is Stimulus only: details in `.claude/rules/frontend.md`.

## Conventions

- **Never read or print `.env`** (it holds API keys). Reading it is blocked in `.claude/settings.json`; to learn which variables exist, ask the user or look at how the code uses `ENV[...]`.
- **Auth is on by default**: `ApplicationController` has `before_action :authenticate_user!`. After logging in Devise returns to the page the user opened, but never to a Turbo Frame request (bell panel, side panel): `TurboFailureApp` in `config/initializers/devise.rb`, so login lands on Today. Public pages must `skip_before_action :authenticate_user!` (see `PagesController`).
- **Authorization with Pundit**: every controller action must call `authorize record` (index actions use `policy_scope(Model)` instead); `verify_authorized` / `verify_policy_scoped` raise if you forget. Devise and `pages` controllers are skipped. One policy per model in `app/policies/`, ownership checked through the space (`record.space.user == user`). Unauthorized requests redirect to root with an alert. Each policy gets a spec in `spec/policies/` using `permissions :show? do ... end`.
- **Routes for all MVP features are already defined** in `config/routes.rb` (some controllers don't exist yet). Plans are created under a space (`/spaces/:space_id/plans/new`); everything else about a plan is shallow (`/plans/:id`).
- **Never edit migrations already merged to main** — teammates have run them. Add a new migration instead.
- **Fixed-value columns are string-backed enums with validation**, e.g. `enum :status, { pending: "pending", done: "done" }, default: "pending", validate: true`. The DB column stays a readable string. Use `validate: { allow_nil: true }` for optional ones. `Crop.category` uses an inclusion check against `Crop::CATEGORIES` instead, since crops are seeded.
- **Units are integers in the smallest unit**: grams (`weight_g`, `*_g_per_kg`) and cents (`*_cents`). Convert to kg/€ only in views. Areas and sun hours are decimals.

## Where the details are (`.claude/rules/`)

The details of each part of the app live in `.claude/rules/`. Each file has `paths:` at the top and loads
only when Claude opens a matching file, so this file stays short. Read the one you need when a task touches
that part of the app, even before opening its files.

| Rule | What's in it |
|---|---|
| `frontend.md` | Forest Glass design system, components, tokens, confirm dialogs, Stimulus, banners, phone dock |
| `planning.md` | Planning chat, proposals, approval, Change my plan, shopping list, quick plan, one active plan per space |
| `ai.md` | ruby_llm rules (schemas, fallbacks, specs never call the AI), `SoilmateContext`, the Chat model |
| `crops.md` | Crop catalog, `GrowingSeason`, regions and crops the AI adds (review by admins), how much to plant, photos, indoors in winter |
| `screens.md` | Current space, Today, My Space, planting page, notifications, profile |
| `tasks-and-weather.md` | Missed tasks and the calendar, care tasks, weather alerts, away mode |
| `data-and-impact.md` | What User and Space hold, impact maths (expected vs actual) |
| `deploy.md` | Heroku setup (Solid Queue inside Puma, memory) |

When you change how something works, update the rule file for that part (not this file), and keep each
rule's `paths:` up to date when files are added or renamed.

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

## In progress / planned (not yet in the code)

- The chat answers synchronously in the request; a background job with streaming could come later.
- The dev-only `/styleguide` page is the live reference for the Forest Glass components (see `docs/design-system.md`); all new screens use them.
- Later user stories: a task calendar (reads existing `tasks.due_on`), AI reading the space photo for more precise advice (the upload already exists), and notifications for alerts (start from `weather_alert` tasks before adding a separate model).
