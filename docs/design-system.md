# Soilmate design system: Forest Glass

Every screen in Soilmate uses one look, **Forest Glass**: a forest photo hero with frosted-glass stats, a light sheet that overlaps it, white rounded cards, deep green actions, lime highlights and a dark floating tab bar. The font is Manrope.

- **Design source:** the "Forest Glass" artboards (Today, My Space, Impact) on the Soilmate design canvas in Claude.
- **Live reference:** run `bin/dev` and open <http://localhost:3000/styleguide> (development only). Every component is rendered there with the real partials, so you can copy the markup from `app/views/pages/styleguide.html.erb`.

## The rules

1. **Build screens from components.** Use the partials in `app/views/components/` and the helpers in `UiHelper` before writing new markup or CSS.
2. **Never hard-code a colour, radius, shadow or font size.** Use the CSS variables in `config/_tokens.scss` (`var(--sm-accent)`, `var(--sm-radius)`...). If you need a new value, add a token first.
3. **Something used 3+ times becomes a component.** Add the SCSS file in `components/`, the partial in `app/views/components/`, and a demo on the styleguide page.
4. **Page-only CSS goes in `pages/`** and should be short. Page CSS that keeps growing usually means a component is missing.
5. **Glass only goes on top of a photo** (hero, crop cards). On the light background, use cards.
6. **Bootstrap is still loaded**, and its variables are mapped to the palette so forms, Devise pages and simple_form look on-brand. For new UI, use the `sm-` components. Bootstrap's grid and utilities (`d-flex`, `mb-3`...) are fine for layout.
7. **Stimulus only** for behaviour (`segmented_controller`, `dismiss_controller`). No inline scripts.
8. **Accessibility:** icon-only buttons need an `aria-label`. Touch targets are at least 44px. Use real `<button>`/`<a>` elements.

## Where things live

| What | Where |
|---|---|
| Raw palette (Sass) | `app/assets/stylesheets/config/_colors.scss` |
| Font | `config/_fonts.scss` (Manrope) |
| **Design tokens (CSS variables)** | `config/_tokens.scss` |
| Bootstrap mapped to the palette | `config/_bootstrap_variables.scss` |
| Component styles | `components/_*.scss`, imported in `components/_index.scss` |
| Component markup | `app/views/components/_*.html.erb` |
| Helpers (icons, pills, progress, avatar, tabs) | `app/helpers/ui_helper.rb` |
| App shell, tab bar, AI button | `app/views/layouts/application.html.erb` |
| Hero photo | `app/assets/images/forest.jpg` |
| Real screens to copy from | `app/views/today/show.html.erb`, `spaces/show.html.erb`, `impacts/show.html.erb` |
| Screen text helpers (greeting, season, units) | `app/helpers/screens_helper.rb` |

## Tokens

| Token | Value | Use for |
|---|---|---|
| `--sm-bg` | `#F3F6F1` | App background, the sheet |
| `--sm-surface` | `#FFFFFF` | Cards |
| `--sm-text` | `#13241A` | Body text, headings |
| `--sm-muted` | `#566459` | Descriptions, meta text |
| `--sm-accent` | `#1F4D33` | Primary buttons, progress fill, checked boxes |
| `--sm-accent-soft` / `--sm-accent-ink` | `#DDEBD6` / `#1F4D33` | Tags, soft badges, icon tiles |
| `--sm-pop` / `--sm-on-pop` | `#B9F26B` / `#13241A` | Active tab, Log harvest, progress highlights. Use sparingly |
| `--sm-spark` / `--sm-on-spark` | `#FF5C7A` / `#13241A` | Neon coral is **the AI's colour, and only the AI's**: the floating ✨ button, "Ask Soilmate" / "New question" (`sm-btn--spark`), the "New:" pill on crops the AI added. Anything else that needs to stand out uses ripe (orange) |
| `--sm-ripe` / `--sm-on-ripe` | `#FF9A3C` / `#13241A` | Orange for **moments that aren't the AI**: "Harvest-ready" (stage pill `:ripe`, My Space pill, calendar scissors), "Pick me!" and full growth meters in the live garden, harvest tasks, celebrations (badge, confetti, the learning path's medal), the missed-tasks count. `--sm-ripe-soft` `#FFEBD6` / `--sm-ripe-ink` `#8F4300` for light tiles, `--sm-ripe-glow` |
| `--sm-spark-soft` / `--sm-spark-ink` | `#FFE3E8` / `#A3122F` | Light coral tile (spare; the calendar's ready rows are plain now) |
| `--sm-warn-soft` / `--sm-warn-ink` | `#FFF1C9` / `#7A5600` | "Important" badges, notices |
| `--sm-danger-soft` / `--sm-danger` | `#FDE7E5` / `#B3261E` | Light red tile or pill with red text/icon (notifications: Today's care, Missed) |
| `--sm-admin` / `--sm-on-admin` / `--sm-admin-soft` / `--sm-admin-ink` | `#C2562F` / `#FFFFFF` / `#FBEEE7` / `#8A3416` | Terracotta, **admin tools only** (the crop review dialog: header band, border, ground), so they never look like the gardener's green app. Never in gardener screens |
| `--sm-info-soft` / `--sm-info-ink` | `#E3EEFA` / `#2F6FB3` | Light blue tile or pill with blue text/icon (notifications: Weather) |
| `--sm-track` | `#E1E9DD` | Progress track, segmented background |
| `--sm-radius` / `--sm-radius-sm` / `--sm-radius-sheet` | 26 / 14 / 30px | Cards / tiles and thumbs / the sheet |
| `--sm-shadow` | soft green shadow | Cards (with the 1px `--sm-border`) |
| `--sm-gutter` | 18px | Screen side padding |

### Notification colours (rule)

Every kind of notification always has the same colour, so people recognise it at a glance. The colour paints the icon tile and the label. There's no separate "urgent" style: weather, missed tasks and crops to pick simply come first. Defined once in `NotificationsHelper::TONES` (a spec checks every kind has one); the CSS is in `pages/_notifications.scss`.

| Notification | Colour | Tokens |
|---|---|---|
| Weather | blue | `--sm-info-soft` / `--sm-info-ink` |
| Harvest-ready | green | `--sm-accent-soft` / `--sm-accent-ink` |
| Today's care | red | `--sm-danger-soft` / `--sm-danger` |
| Missed | red | `--sm-danger-soft` / `--sm-danger` |
| Admin review (admins only) | terracotta | `--sm-admin-soft` / `--sm-admin` |
| Your impact | yellow | `--sm-warn-soft` / `--sm-warn-ink` |

A new kind of notification needs a row here and in `TONES`.

Type scale: `--sm-fs-h1` 25px (screen title), `--sm-fs-h2` 20px (section), `--sm-fs-h3` 17px (card title), `--sm-fs-item` 15.5px (list item), `--sm-fs-sm` 13px (descriptions). Headings are weight 800 with `-0.02em` tracking. Use the `.sm-h1/.sm-h2/.sm-h3` classes.

## Screen anatomy

Most signed-in screens follow the same structure:

```erb
<%= render "components/hero", subtitle: "Today Plan", location: "#{@space.city} • #{@space.kind.humanize}" do %>
  <%= render "components/ring", value: "#{@done}/#{@total}", label: "Daily Tasks done" %>
  <%= render "components/hero_caption", text: "Spring Cycle" %>
<% end %>

<%= render "components/sheet" do %>
  <%= render "components/screen_header", title: "Good morning, #{current_user.first_name}", badge: "Active plan" %>
  <%= render "components/section_header", title: "Today's Plant Care", subtitle: "2 tasks remaining" %>
  <%= render partial: "tasks/task", collection: @tasks %>  <%# which renders components/task_card %>
<% end %>
```

The layout adds the floating tab bar and the "Ask Soilmate AI" button for signed-in users, so pages don't render them. Pages without a hero (forms, settings) wrap their content in `<main class="sm-page sm-page--under-topbar">` and render `components/topbar` first (see `harvests/new`). Devise pages get a plain `sm-page` automatically.

The top bar is fixed and see-through glass on the photo, at every screen size. Once the white sheet scrolls under it, it turns translucent deep green with more blur (`data-scrolled`, set by `topbar_controller.js`; colour `--sm-nav-scrolled`), so its white text stays readable. Pages without a photo (`sm-page--under-topbar`) keep a solid dark bar.

## Responsive layout

Phone styles are the default. Two breakpoints layer on top (Sass variables in
`config/_tokens.scss`, because CSS variables can't go in media queries):

| Width | Name | What changes |
|---|---|---|
| under 640px | phone | The approved design, pixel for pixel. Don't change it when adding desktop styles. |
| `$sm-bp-tablet` 640px+ | tablet | The photo hero and bars span the window; sheet content is one centred column (`--sm-form-max`, 40rem). Two-ring heroes keep their rings as a pair in the middle. |
| `$sm-bp-wide` 1024px+ | laptop | The bottom tab bar is hidden and the same links (`.sm-topnav`) show in the fixed top bar next to the bell (the same glass as on phones, green once scrolled); AI button goes bottom-right, sheet content widens to `--sm-content-max` (70rem), `.sm-split` turns into two columns, the crop carousel becomes a grid. |

Rules:

- Write phone CSS first, then `@media (min-width: $sm-bp-tablet)` / `$sm-bp-wide` overrides. Never `max-width` queries.
- Screens with a summary plus a list use `.sm-split` inside the sheet. On phones it stacks (side first);
  on laptops the side column stays in view while the main column scrolls:

  ```erb
  <div class="sm-split">
    <div class="sm-split__side"> summary cards </div>
    <div class="sm-split__main"> lists, charts </div>
  </div>
  ```
  Today doesn't split: one full-width column (the tasks box, then the calendar; no Ready to pick card: ripe crops are notifications), with the
  task cards as tiles in two columns on laptops (`.sm-task-grid`). The weather is a pill in the top bar.
- Forms and simple pages use `.sm-page`, which never gets wider than 40rem.
- A sheet with only a short text block (e.g. the visitor home) uses `render "components/sheet", narrow: true`.

## Components

All locals are plain values (strings, numbers, booleans), not models, so the same partial works anywhere. Do the formatting (grams to kg, cents to €) in a helper or model method, not in the partial.

| Component | Usage |
|---|---|
| Hero | `render "components/hero", subtitle:, location:, photo: (opt), short: (opt) do ... end` |
| Ring (glass stat) | `render "components/ring", value:, label:, overline: (opt), size: nil/:md/:sm, position: :center/:left/:right` |
| Hero caption | `render "components/hero_caption", text:` |
| Sheet | `render "components/sheet" do ... end` |
| Screen header | `render "components/screen_header", title:, subtitle: (opt), badge: (opt), badge_variant: (opt, default :pop)`. Pass a block to put a button on the right; for several buttons wrap them in `<div class="sm-screen-head__actions">` (phones: their own row under the title, equal widths; tablets up: on the right) |
| Card | `render "components/card", title: (opt), icon: (opt), aside: (opt), aside_variant: (opt), variant: (opt), foldable: (opt key) do ... end`. `foldable: "today-tasks"` gives a ▴/▾ button on the right of the head that folds the content away on every screen (`fold_controller.js`, remembered in the browser under that key). `variant: :danger` (red border, icon and title) for something that went wrong; `variant: :list` for rows in one box with hairlines (list rows); Today's Plant Care is one `variant: :list` box: its task cards sit in `<div class="sm-task-grid">`: calm tiles on the light background (sorted by crop, `TodayOverview`; title and minutes, the crop tag and kind icon top right, no Done pill (a ticked card is crossed out); two columns from laptops up, equal height per row), and the Missed tasks fold at its bottom (`<details id="missed" class="sm-fold">`, coral count pill `variant: :spark`) |
| Section header | `render "components/section_header", title:, subtitle: (opt)` or `link_text:, link_path:`; `caption:` (line under the title) and `badge:` (pill on the right) |
| Task card | From a task: `render "components/task_card", **task_card_locals(task)`. By hand: `render "components/task_card", title:, description:, tag:, minutes:, done:, badge:, badge_variant: :warn, toggle_url:, toggle_params:, path:, steps:, kind:, kind_icon:, kind_label:, tag_path:` (kind = `task_kind(task)`: droplet watering (blue), sprout care and wrench maintenance (green), cloud weather (amber), scissors = picking only (coral, `kind: "harvest"` for `Task#harvest?` tasks). Calm layout: the title and minutes next to the photo, Done (or Weather alert), the crop tag and the kind's round icon (its name is the tooltip) in the top right corner (`sm-task__corner`; on phones on a line above the title); no Important pill, and only an arrow in the card's bottom right corner (placed on the corner, no row of its own) to open the steps (no "Step-by-step guide" words; screen readers hear "Show the steps"). No time-of-day badge. Without a crop photo the kind's icon fills the photo tile. steps = guide folded inside the card, from `task_steps(task)`; Today uses it) |
| Donut chart | `render "components/donut", percent:, label:, aria_label:` (one share, e.g. harvest picked vs expected on Impact) |
| Fact list | `render "components/fact_list", items: [{ icon:, label:, value:, note:, note_variant:, percent: (opt), percent_label: (opt) }]` (compact rows for narrow cards, e.g. a plant's needs in the live garden's popover; Impact's savings via `impact_fact_items(actual, expected, harvest:)`; the crop page's About box: harvest, first harvest, space, sun, happy at). `percent:` adds a thin bar under the row (crop page: picked of the expected harvest) |
| Article | `render "components/article", title:, sections: [{ title:, text: }], lead: (opt), kicker: (opt), note: (opt { title:, text: })`: text to read like a blog post, headings without icons, readable line length (crop page "Growing basil": story, How much to plant, How to sow, Watering, Watch out for…, the amber note is "Grow it indoors for now"). With `learning:` it shows a learning path instead of the sections |
| Learning path | `render "components/learning_path", **learning_path_locals(planting, CropLessons.new(crop, quantity))` (or as the article's `learning:`): the crop guide as a little course. A bar "3 of 8 lessons", one lesson per section, always open (no folds), with an icon (`PlantingsHelper::LESSON_ICONS`) and "Got it" on the right under the text (lime on the highlighted lesson, which has a lime outline that breathes gently; soft on the others; the highlight moves to the lesson after the one just learned); learned lessons get a green tick and "Learned". "Got it" rains 🌱 down the screen (`sprout_rain_controller.js`, `.sm-sprout-rain`) and the page reloads in place (morph, scroll kept). Once all are learned, the badge ("Basil expert": coral medal on light lime, a celebration moment) pops in with sparkles right after the last one (`burst_controller.js`). Nothing is locked. Motion off with reduced motion |
| Guide list | `render "components/guide_list", items: [{ icon:, title:, text:, variant: (:warn / :pop) }]`: advice rows with an icon, a heading and the text below. Short advice lists, e.g. the Profile's "Before you go" tips for a trip (`trip_tip_items`); the crop page reads as an article instead |
| Back link | `render "components/back_link", path:, label:` — arrow + label, top left of every page that isn't a tab (Today, My Space, Impact): forms, chats, plans, profile, crop page, task guide. Never a bare "← text" link |
| Confirm dialog | Any form with `data: { turbo_confirm: "What happens" }` opens a white rounded dialog (SweetAlert2 styled by `components/_dialog.scss`, set up once by `confirm_dialog_controller.js` on `<body>`) instead of the browser's grey box. Optional: `confirm_title:`, `confirm_button:`, `confirm_cancel:`, and `confirm_loading:` for a spinner after confirming until the next page loads (Approve plan: `approval_confirm_data(message)` in `PlanningHelper`). |
| Plant loss | `render "components/plant_loss", crop_name:, plan_path:`: the same dialog as Celebration (`celebration_controller.js`), no confetti, after marking a crop as died: a joke ("gone to the great compost heap in the sky"), then something kind, "Plan something new" and "Thanks". |
| Celebration | `render "components/celebration", **celebration_locals(HarvestCelebration.new(harvest).call)`: a dialog that opens by itself (`celebration_controller.js`) after logging a harvest (from Today, a crop page, My Space or Impact it always ends on My Space): the crop's own live garden drawing (its family, ripe, bouncing once), confetti, "Congratulations!" over "You just grew your own basil" (`harvest_crop_noun`: plural for crops you pick several of, `ImpactHelper::CROP_PLURALS`), a fact list in this order: picked ("50 g of basil"), € saved (cents for small amounts, "€0.80"), CO₂ "like not driving x km", plastic "about n punnets"; then a soft "This season so far" line (kg picked · € saved · CO₂ avoided, from `ImpactCalculator`'s actual via `HarvestCelebration`'s `season:`) and two buttons, Keep growing (closes) and See my impact. All motion off with reduced motion; the card scrolls on small phones (no gardener levels: they were unclear). My Space shows it once via `flash[:celebrate_harvest]`. No styleguide demo, since it opens itself |
| Task done celebration | Automatic on every task tick and "Mark as done" (`form: task_done_form(done)` in `TasksHelper`, `task_done_controller.js`, `components/_task_done.scss`): the tick pops green (`--sm-ease-bounce`), leaves and lime/coral sparkles burst out, the card glows green and settles, then the form is sent (about `--sm-duration-celebrate`). Undoing a done task plays nothing. Reduced motion: sent straight away. Today reloads with Turbo morph (the same elements and Stimulus controllers stay), so the controller keeps no state of its own: the "already played" mark is a `data-celebrated` on the form, and `connect()` clears leftovers |
| Onboarding motion | `pages/_onboarding.scss`: each step's dialog rises in, its parts fade up one after another, the progress bar grows from the previous step (`--sm-progress-from` on `.sm-onboarding__progress`, `@previous_progress` in `OnboardingController`), the logo sprout sways, a ticked chip pops. All inside `prefers-reduced-motion: no-preference` |
| Crop review (admins) | `render "components/crop_review", crops: crop_review_items(crops_to_review)` (in the layout): a terracotta dialog (`--sm-admin` tokens: header band, border, light terracotta ground; one region per row when a crop grows in several countries) that opens by itself (`modal_controller.js`) for admins while crops the AI added wait for review. Each crop is a white card (photo thumb, name, "Suggested by Ana · Leafy", a fact list with the local planting months per region, harvest days, sun, spacing, price, and the local tips) with Reject (`sm-btn--outline`) and Approve (`sm-btn--pop`) on the right; "Later" (`sm-btn--ghost`) at the bottom. In the planning chat the same crops show as coral "New: …" pills (an AI moment). No styleguide demo, since it opens itself |
| Expandable card | `<details class="sm-card sm-expand"><summary class="sm-expand__summary">icon tile + title + pill</summary>…</details>` (the crop picker in the planning chat). My Space doesn't fold: each space's card (`<section class="sm-card sm-space-card">`) starts with a plain header (`spaces/_head`, `<header class="sm-space-head">`: icon tile, name, crop count, then the medium "Active plan" / "harvest-ready" pill and a soft green `sm-btn sm-btn--soft sm-btn--sm` "Change my plan" (like Edit space); on phones these two drop under the name), then the crop tiles |
| Form actions | `<div class="sm-form-actions">` around Save (or Approve this plan) and `render "plans/delete_button", plan:`: two equal halves, the same height; a lone button takes the full width. On the plan form and in the planning chat's proposal |
| Fold inside a card | `<details class="sm-fold"><summary class="sm-fold__summary">Label</summary>…</details>`: hairline, green summary with ▾ (▴ when open; every fold uses the arrows `--sm-fold-open` / `--sm-fold-close` from the tokens, never "+") (e.g. the missed tasks on Today) |
| Call to action | `render "components/cta_card", title:, text:, icon: do button end`: neon lime card with a glow for the one next step that matters (Today and My Space when a space has no plan: "Plan Terrace Berlin with Soilmate" → straight into the planning chat). At most one per screen |
| Crop picker | `render "components/crop_picker", url:, groups: crop_picker_groups(CropChoices result), open:` (`PlanningHelper`): the whole catalog in groups (`Crop::GROUPS`) as choice chips; crops that can't go in now are dashed and greyed with the reason ("plant Mar–Jun", "needs 6 h of sun"); liked food has a coral heart and starts ticked. Sends `crop_ids[]` to a planning chat's messages. Folded at the top of planning chats |
| Shopping list | `render "spaces/shopping_list", list:` below the crops in each space's card on My Space: an `sm-fold` (header always visible, ▾ opens, ▴ closes) with `shopping_list_items(ShoppingList result)` (seeds and plants with a sprout, supplies with a bag) |
| Crop task card | Today, when a space has several tasks for one crop: `render "components/crop_task_card", **crop_task_card_locals(tasks)` (`TodayHelper`) (tasks from `TodayOverview`'s `crops:`). The crop's photo and name (both open its page) with all the tasks' minutes, each kind's icon once in the top right corner; under it each task with its own round tick (ticking one doesn't tick the others, the ring still counts tasks); each task has its own arrow on its line that opens its steps under it (`components/task_steps`, shared with the task card). Crossed out once all are done |
| Task row (compact list) | From a task: `render "components/task_row", **task_row_locals(task, show_space:)`. Kind icon · title · when; opens to show steps and "Mark as done" (calendar, Missed, crop page Next steps). Task cards also take `photo:` (crop thumb). `quick_check: true` (a render local) puts the task cards' round tick in front of the row and replaces the "Mark as done" button (the row then only opens to its steps; no Skip anywhere); `photo:` shows the crop's photo instead of the kind icon. Today's Missed uses `missed_row_locals(task)` (photo and `open=missed` so the card stays open after a tick: tick · photo · one line · ▾); `show_day: false` inside a day |
| Day (short calendar) | `render "components/day", **week_day_locals(day) do … task rows … end`. Date tile (weekday over the number) · "Tomorrow" · kind icons · "2 tasks · 15 min"; opens to its tasks. A day without tasks reads "Nothing planned". Used inside a week of the calendar |
| Week + calendar | `render "shared/calendar", calendar: TaskCalendar result, show_space:` (only on Today, full width below the tasks box; only weeks with something planned, see `calendar_months`). Month tabs (only with two months or more) (`sm-segmented sm-calendar__months`, `calendar_months`), each holding that month's `components/week_chip`s (wrapping grid, no sideways scroll; (title "This week" / "Next week" / "21–27 Dec", "16 tasks"; faded = not planned yet), which switch the `components/week` panel below (`tabs` Stimulus controller, `role="tab"` / `tabpanel`): dates + "12 tasks · 40 min", then the week's `components/day` rows, which open to task rows. No harvest rows: a day with a crop ready to pick gets the coral scissors among its kind icons (tooltip "Kale harvest-ready") and says so in its summary; such a day shows even without tasks (it then doesn't open). Locals from `calendar_week_locals`. Empty weeks: "Nothing planned" / "Care not planned yet" |
| Donut summary | `.sm-donut-summary`: `components/donut` with a big number and a muted line beside it (Impact "This season", followed by its fact list and a "Per space" fold; Today has no donut: its ring in the photo counts the tasks). The donut takes `value:` to show something else in the middle, e.g. days to go |
| Crop tile (small crop card) | `render "components/crop_tile", title:, path:, percent:, eta:, badge:, badge_variant:, photo:` inside `<div class="sm-tile-grid">`; My Space uses it for every space's crops (`spaces/_crop_tiles`) |
| Live garden | `render "spaces/live_garden", summary:` inside each space's folding card on My Space, under its crops (data: `LiveGarden`, MySpaceOverview's `garden:`; `components/_live_garden.scss`). An animated drawing of the space, zoomed out to about 400px high on laptops. Up to `LiveGarden::PLANTER_MAX_CROPS` (4) crops, and always on phones: "Inside your planter" (side view cut open, drawn to scale by `PlanterLayout`: `PlanterLayout::FULL_WIDTH_M` (3 m) or more fills the scene, shorter planters are narrower and centred, each crop's part follows its area; plants keep their size; roots as deep as the growth %, a growth meter per plant; phones put the % in the soil instead of on the meter, and with more than 3 crops show only the % there and list the crops under the drawing). More crops on tablets and laptops: "Your mini balcony" (isometric at the space's length × width, `IsoBalcony`; labelled like the planter: the same growth meter (`.sm-meter`, upright bar with the % on top) beside each crop's plants (coral with "Pick me!" when harvest-ready) and its name and days to go in a small white chip on its box's front, halfway up the nearest corner (`IsoBoxes`' `label_y`), zooming with the drawing). None: an empty planter with "Add your first crop". **No measurements on the card** (no ruler, no metres): the size only shows through the drawing. Plant drawings are inline SVGs in `app/assets/images/garden/`, one per family (`GardenPlantsHelper::FAMILIES`; every seeded crop has its own in `CROP_FAMILIES`, checked by a spec, and `generic` is only the fallback for crops added later; seedlings are a sprout; `garden-fruit` parts hidden until the crop fruits and coloured with `--fruit-color`). Sky from the same `WeatherNow` answer as the weather pill: sun, partly cloudy, cloudy (grey), drizzle (a few light drops), rain (darker grey, from `LiveGarden::RAIN_CHANCE_PERCENT` (70%) chance of rain too), storm (a downpour or thunder: darkest, many drops), snow, night with the moon (rain still falls); plain sun without weather. Clouds are small separate drawings in the top band; colours in the `--sm-garden-*` tokens. Missed task: a red "!" bubble linking to it; ready: coral "Pick me!" (basket only on phones). Tap targets are at least `--sm-tap` (44px). Each plant stands centred in its part right above its roots; its growth meter hangs off its right side. Roots: `roots-fibrous.svg` inline for every crop, 40% size at the start to full size when ready, scaled from the top. Soil depth from `LiveGarden`'s `soil:` (the space's soil depth, else a guess from what it grows in): `--soil` 23% of the planter (19% shallow, 28% deep) on tablets and laptops, a little deeper on phones. Just picked (a harvest in the last `LiveGarden::REGROW_DAYS`, 7): no "Pick me!", no fruit, "Just picked", then ready again if it still is; crops set to done leave the planter (their part becomes "Room to grow"). Tapping a plant opens a native popover with its needs (`garden_needs`), days to go and a link to the crop. The head's right side, in this order and all the size of a medium pill: a round grey "?" (`sm-btn--ghost sm-btn--sm`), the "1 ready" pill (no LIVE badge), "Low sun" when needed, and "Edit space" (`sm-btn--soft sm-btn--sm`). The "?" opens "What the signs mean" (a popover like the plants' cards, just after the card, `spaces/_live_garden_legend` with `LiveGardenHelper::LEGEND`): each row shows the sign itself, small (`.sm-sign__sample`: the red ! bubble, the orange Pick me! tag, a half and a full growth bar, sprout › leaf › basket, a plant with a pulsing tap ring, the amber Low sun pill, sun/cloud/rain/snow) next to one short line (50 characters at most), no titles, because phones can't hover over the signs. "Edit space" (just "Edit" on phones) opens a `<dialog>` (`modal_controller.js`) for everything about the space the card shows: kind, city, facing (its description), length and width (they set the size), sun hours, growing methods and soil depth; name, water, rain and wind stay on the full space form ("More about this space"). When some crops want more sun than the space gets (`LiveGarden`'s `low_sun:`), the header has an amber "Low sun" pill ("Low sun for some crops" on laptops) and those plants' popovers say "More than your space gets" in amber on the Sun row. The live garden replaced the space's facts (size, sun, growing in) and the old photo layout picture that used to fold open in the space's card (the card now has just a header, `spaces/_head`). Motion is CSS only (±1.5° sway over 4–6 s, fruit 1px, rain) and stops with `prefers-reduced-motion`. Sass compresses the CSS again in test/production, so don't write CSS `min()` / `max()` / `clamp()` in rules (use `max-width` / `min-width`, or put them in a token's value, like `--sm-fs-garden-label-fluid`) |
| Media card (crop) | `render "components/media_card", title:, meta:, percent:, eta:, where:, badge:, photo:, path:` inside `<div class="sm-scroller">` |
| List row (harvest) | `render "components/list_row", title:, value:, tag:, meta:, photo:, edit_path:, delete_path:, item_name:` (pencil and bin icon buttons when the paths are given; 40px square photo with rounded corners). Several rows go in one box: `render "components/card", title:, variant: :list do … rows … end` (hairline between rows; Impact "Recent Basket Pickings", My plans, My spaces). `icon:` shows an icon tile instead of the photo, `tag_variant:` colours the pill (`:pop` lime for an active plan), `value:` is optional; the title link opens the item |
| Stat tile | `render "components/stat", value:, label:, sub:` inside `<div class="sm-stat-grid">` |
| Bar chart | `render "components/bar_chart", bars: [{ label:, value:, height: 0-100, current: }]` |
| Segmented toggle | `render "components/segmented", name:, label:, options: [[label, value]], selected:, submit: (opt)` (works inside forms; `submit: true` saves on click) |
| Choice chips | `render "components/choice_chips", name:, label:, options: [[label, value]], selected:, multiple: (opt)` (real checkboxes or radios styled as pills; `multiple: true` for checkboxes, then use a `[]` name) |
| City field | `render "components/city_field", f: f` inside a Space form. Drop list of world cities (Open-Meteo geocoding via `/cities?q=`, `CitySearch` service, `city_search_controller.js`); picking one also fills `latitude`/`longitude` |
| Password fields | `render "components/password_fields", f: f, label: (opt), confirmation_label: (opt), required: (opt), hint: (opt)`. Password + confirmation with the rules from `User::PASSWORD_RULES` ticked live (`password_rules_controller.js`), "Passwords match" and Show/Hide |
| Weather pill | `render "components/hero", …, weather: WeatherNow result, city:` passes it to the top bar, which renders `components/weather_pill`: a see-through glass pill right of the Soilmate name (glass; there is no location pill, it couldn't be clicked). Phones: sky icon and temperature; tablets add city, sky and high/low; laptops also the chance of rain. Only on Today; there is no weather card in the page |
| Notification panel | Part of `components/topbar`: the bell opens a panel over the page, like the Mac's Notification Center (`notification_center_controller.js`, `components/_notification_center.scss`). It loads `notifications/index`'s `notification_center` turbo frame only when opened (opening marks them seen). Closes with ×, Esc or a click outside. Without JS the bell links to `/notifications`. Its frame has `target="_top"` (Turbo only swaps a frame's content, not its attributes), so a card opens its page in the whole window. Each card goes to the section it's about (`NotificationsHelper`): missed → the Missed fold in Today's Plant Care, opened (`today_path(open: "missed", anchor: "missed")`); today's care → `#todays-tasks`; ready to pick → Log harvest; weather → the task's guide; this week's harvest → Impact's `#recent-pickings` |
| Tab bar / AI button | rendered by the layout inside `.sm-dock`. Tabs come from `UiHelper#sm_tab_items`; the AI button uses `UiHelper#sm_ai_path`. On phones the dock slides away while scrolling down and back when scrolling up (`dock_controller.js`, `data-hidden`, `--sm-duration-slow`) |
| Side panel | Laptops only (`$sm-bp-wide`): the ✨ button and every Log harvest button open their page in a panel that slides in from the right, `--sm-side-panel-w` wide, and the page stays visible (`side_panel_controller.js` on `<body>`, `components/_side_panel.scss`, markup in the layout). Add `data: { action: "click->side-panel#open" }` to a link (`"submit->side-panel#open"` to a form); the target page wraps its content in `<turbo-frame id="side_panel" target="_top" class="sm-panel-frame">` and sets `content_for :side_panel_page` (chats/show, harvests/new). Links and forms inside open in the whole window; the back link is hidden in the panel. Closes with × or Esc. Phones and tablets go to the page |

Helpers:

```erb
<%= sm_icon :bell %>                         <%# icons: sprout building bell checklist check clock arrow sparkles calendar home trending camera plus close %>
<%= sm_pill "Important", variant: :warn %>   <%# variants: nil :pop :warn :solid :outline · sizes: :sm :md %>
<%= sm_progress 70, label: "Space planted" %>
<%= sm_avatar current_user.first_name %>
```

Button classes: `sm-btn` (primary), `sm-btn--soft`, `sm-btn--pop`, `sm-btn--spark` (coral, only for the AI: "New question" on My chats), `sm-btn--sm` (the same font and size as `sm-pill--md`, for an action beside one; its tap area is still 44px), `sm-btn--lg`, `sm-btn--block`, `sm-btn--icon` (round, needs `aria-label`). simple_form's `f.button :submit` already uses `sm-btn`.

## Adding a component

1. Check the styleguide first. It might already exist, or a variant (modifier class) might be enough.
2. Add `components/_thing.scss` using BEM-style names with the `sm-` prefix (`.sm-thing`, `.sm-thing__part`, `.sm-thing--variant`) and tokens only. Import it in `components/_index.scss`.
3. Add `app/views/components/_thing.html.erb`. Start it with a comment listing its locals.
4. Add a demo to `app/views/pages/styleguide.html.erb`.
5. If it has a helper, add a spec in `spec/helpers/ui_helper_spec.rb`.
