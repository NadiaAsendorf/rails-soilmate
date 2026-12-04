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
| `--sm-spark` / `--sm-on-spark` | `#FF5C7A` / `#13241A` | Neon coral for **moments** only: the AI button, "Ready to pick" (stage pill, Today's card, calendar), celebration badge. At most one per card; never normal buttons or body text. Pill: `sm_pill ..., variant: :spark` |
| `--sm-spark-soft` / `--sm-spark-ink` | `#FFE3E8` / `#A3122F` | Light coral rows (calendar: ready to pick) |
| `--sm-warn-soft` / `--sm-warn-ink` | `#FFF1C9` / `#7A5600` | "Important" badges, notices |
| `--sm-danger-soft` / `--sm-danger` | `#FDE7E5` / `#B3261E` | Light red tile or pill with red text/icon (notifications: Today's care, Missed) |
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
| Ready to pick | green | `--sm-accent-soft` / `--sm-accent-ink` |
| Today's care | red | `--sm-danger-soft` / `--sm-danger` |
| Missed | red | `--sm-danger-soft` / `--sm-danger` |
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
  <%= render "components/screen_header", title: "Good morning, #{current_user.first_name}", badge: "On Track" %>
  <%= render "components/section_header", title: "Today's Plant Care", subtitle: "2 tasks remaining" %>
  <%= render partial: "tasks/task", collection: @tasks %>  <%# which renders components/task_card %>
<% end %>
```

The layout adds the floating tab bar and the "Ask Soilmate AI" button for signed-in users, so pages don't render them. Pages without a hero (forms, settings) wrap their content in `<main class="sm-page sm-page--under-topbar">` and render `components/topbar` first (see `harvests/new`). Devise pages get a plain `sm-page` automatically.

The top bar is fixed and 90% see-through, so it sits on the photo and blurs the sheet as it scrolls under.

## Responsive layout

Phone styles are the default. Two breakpoints layer on top (Sass variables in
`config/_tokens.scss`, because CSS variables can't go in media queries):

| Width | Name | What changes |
|---|---|---|
| under 640px | phone | The approved design, pixel for pixel. Don't change it when adding desktop styles. |
| `$sm-bp-tablet` 640px+ | tablet | The photo hero and bars span the window; sheet content is one centred column (`--sm-form-max`, 40rem). Two-ring heroes keep their rings as a pair in the middle. |
| `$sm-bp-wide` 1024px+ | laptop | The bottom tab bar is hidden and the same links (`.sm-topnav`) show in the fixed top bar next to the bell, which turns solid dark; AI button goes bottom-right, sheet content widens to `--sm-content-max` (70rem), `.sm-split` turns into two columns, the crop carousel becomes a grid. |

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
| Screen header | `render "components/screen_header", title:, subtitle: (opt), badge: (opt), badge_variant: (opt, default :pop)`. Pass a block to put a button on the right |
| Card | `render "components/card", title: (opt), icon: (opt), aside: (opt), aside_variant: (opt), variant: (opt) do ... end`. `variant: :danger` (red border, icon and title, with `aside_variant: :danger` for a red pill) only for something missed: Today's Missed card |
| Section header | `render "components/section_header", title:, subtitle: (opt)` or `link_text:, link_path:`; `caption:` (line under the title) and `badge:` (pill on the right) |
| Task card | From a task: `render "components/task_card", **task_card_locals(task)`. By hand: `render "components/task_card", title:, description:, tag:, minutes:, done:, badge:, badge_variant: :warn, toggle_url:, toggle_params:, path:, steps:, kind:, kind_icon:, kind_label:, tag_path:` (kind = `task_kind(task)`: droplet watering, scissors maintenance, cloud weather, sprout care; steps = guide folded inside the card, from `task_steps(task)`; Today uses it) |
| Donut chart | `render "components/donut", percent:, label:, aria_label:` (one share, e.g. harvest picked vs expected on Impact) |
| Fact list | `render "components/fact_list", items: [{ icon:, label:, value:, note:, note_variant: }]` (compact rows for narrow cards, e.g. a space's size, sun, container). Also a plan's estimates on My Space (same look as Impact's "This season") |
| Guide list | `render "components/guide_list", items: [{ icon:, title:, text:, variant: (:warn / :pop) }]`: advice rows with an icon, a heading and the text below (crop page "Growing guide": How to sow, Watering, Watch out for amber, Ready to pick when lime, Good neighbours, In the kitchen, How to keep it; built by `crop_guide_items(crop)`). Use it when the rows are sentences; for short values use the fact list |
| Back link | `render "components/back_link", path:, label:` — arrow + label, top left of every page that isn't a tab (Today, My Space, Impact): forms, chats, plans, profile, crop page, task guide. Never a bare "← text" link |
| Celebration | `render "components/celebration", **celebration_locals(HarvestCelebration.new(harvest).call)`: a dialog that opens by itself (`celebration_controller.js`) after logging a harvest, with a smiling planet, confetti (off with reduced motion), what it saved as a fact list (€, CO₂ "like not driving x km", plastic "about n punnets") and the level bar (Seedling → Master Grower). My Space shows it once via `flash[:celebrate_harvest]`. No styleguide demo, since it opens itself |
| Expandable card | `<details class="sm-card sm-expand"><summary class="sm-expand__summary">icon tile + title + pill</summary>…</details>` (crop page Next steps, My Space space details) |
| Fold inside a card | `<details class="sm-fold"><summary class="sm-fold__summary">Label</summary>…</details>`: hairline, green summary with "+" (crop page "Update the stage", My Space "Shopping list") |
| Call to action | `render "components/cta_card", title:, text:, icon: do button end`: neon lime card with a glow for the one next step that matters (Today and My Space when a space has no plan: "Plan Terrace Berlin with Soilmate" → straight into the planning chat). At most one per screen |
| Crop picker | `render "components/crop_picker", url:, groups: crop_picker_groups(CropChoices result), open:` (`PlanningHelper`): the whole catalog in groups (`Crop::GROUPS`) as choice chips; crops that can't go in now are dashed and greyed with the reason ("plant Mar–Jun", "needs 6 h of sun"); liked food has a coral heart and starts ticked. Sends `crop_ids[]` to a planning chat's messages. Folded at the top of planning chats |
| Shopping list | `render "components/fact_list", items: shopping_list_items(ShoppingList result)` inside an `sm-fold` on My Space (seeds and plants with a sprout, supplies with a bag) |
| Task row (compact list) | From a task: `render "components/task_row", **task_row_locals(task, show_space:)`. Kind icon · title · when; opens to show steps and "Mark as done" (calendar, Missed, crop page Next steps). Task cards also take `photo:` (crop thumb). `skippable: true` adds a quiet "Skip" (`sm-btn--ghost`) for missed tasks; `show_day: false` inside a day |
| Day (short calendar) | `render "components/day", **week_day_locals(day) do … task rows … end`. Date tile (weekday over the number) · "Tomorrow" · kind icons · "2 tasks · 15 min"; opens to its tasks. A day without tasks reads "Nothing planned". Used inside a week of the calendar |
| Week + calendar | `render "shared/calendar", calendar: TaskCalendar result, show_space:` (Today under the tasks, My Space instead of "Coming up"). A sideways strip of `components/week_chip` (title "This week" / "Next week" / "21–27 Dec", "16 tasks"; coral dot = a crop ready that week; faded = not planned yet) switches the `components/week` panel below (`tabs` Stimulus controller, `role="tab"` / `tabpanel`): dates + "12 tasks · 40 min", coral "ready to pick" rows (`--sm-spark-soft`, link to the crop), then the week's `components/day` rows, which open to task rows. Locals from `calendar_week_locals`. Empty weeks: "Nothing planned" / "Care not planned yet" |
| Donut summary | `.sm-donut-summary`: `components/donut` with a big number and a muted line beside it, then `components/fact_list` (Impact "This season", Today "Daily Tasks", crop page "Progress"). The donut takes `value:` to show something else in the middle, e.g. days to go |
| Crop tile (small crop card) | `render "components/crop_tile", title:, path:, percent:, eta:, badge:, badge_variant:, photo:, action_text:, action_path:` inside `<div class="sm-tile-grid">`; My Space uses it for every space's crops (`spaces/_crop_tiles`) |
| Media card (crop) | `render "components/media_card", title:, meta:, percent:, eta:, where:, badge:, photo:, path:` inside `<div class="sm-scroller">` |
| List row (harvest) | `render "components/list_row", title:, value:, tag:, meta:, photo:, edit_path:, delete_path:, item_name:` (pencil and bin icon buttons when the paths are given) |
| Stat tile | `render "components/stat", value:, label:, sub:` inside `<div class="sm-stat-grid">` |
| Bar chart | `render "components/bar_chart", bars: [{ label:, value:, height: 0-100, current: }]` |
| Segmented toggle | `render "components/segmented", name:, label:, options: [[label, value]], selected:, submit: (opt)` (works inside forms; `submit: true` saves on click) |
| Choice chips | `render "components/choice_chips", name:, label:, options: [[label, value]], selected:, multiple: (opt)` (real checkboxes or radios styled as pills; `multiple: true` for checkboxes, then use a `[]` name) |
| City field | `render "components/city_field", f: f` inside a Space form. Drop list of world cities (Open-Meteo geocoding via `/cities?q=`, `CitySearch` service, `city_search_controller.js`); picking one also fills `latitude`/`longitude` |
| Password fields | `render "components/password_fields", f: f, label: (opt), confirmation_label: (opt), required: (opt), hint: (opt)`. Password + confirmation with the rules from `User::PASSWORD_RULES` ticked live (`password_rules_controller.js`), "Passwords match" and Show/Hide |
| Notification panel | Part of `components/topbar`: the bell opens a panel over the page, like the Mac's Notification Center (`notification_center_controller.js`, `components/_notification_center.scss`). It loads `notifications/index`'s `notification_center` turbo frame only when opened (opening marks them seen). Closes with ×, Esc or a click outside. Without JS the bell links to `/notifications` |
| Tab bar / AI button | rendered by the layout inside `.sm-dock`. Tabs come from `UiHelper#sm_tab_items`; the AI button uses `UiHelper#sm_ai_path` (live once `ChatsController` exists) |

Helpers:

```erb
<%= sm_icon :bell %>                         <%# icons: sprout building bell checklist check clock arrow sparkles calendar home trending camera plus close %>
<%= sm_pill "Important", variant: :warn %>   <%# variants: nil :pop :warn :solid :outline · sizes: :sm :md %>
<%= sm_progress 70, label: "Space planted" %>
<%= sm_avatar current_user.first_name %>
```

Button classes: `sm-btn` (primary), `sm-btn--soft`, `sm-btn--pop`, `sm-btn--lg`, `sm-btn--block`, `sm-btn--icon` (round, needs `aria-label`). simple_form's `f.button :submit` already uses `sm-btn`.

## Adding a component

1. Check the styleguide first. It might already exist, or a variant (modifier class) might be enough.
2. Add `components/_thing.scss` using BEM-style names with the `sm-` prefix (`.sm-thing`, `.sm-thing__part`, `.sm-thing--variant`) and tokens only. Import it in `components/_index.scss`.
3. Add `app/views/components/_thing.html.erb`. Start it with a comment listing its locals.
4. Add a demo to `app/views/pages/styleguide.html.erb`.
5. If it has a helper, add a spec in `spec/helpers/ui_helper_spec.rb`.
