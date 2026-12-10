---
paths:
  - "app/views/**"
  - "app/assets/stylesheets/**"
  - "app/javascript/**"
  - "app/helpers/**"
  - "docs/design-system.md"
  - "config/importmap.rb"
---
# Frontend: Forest Glass, components, Stimulus

Loaded only when working on the files above (see the rules index in CLAUDE.md).

- **Frontend: the Forest Glass design system.** All UI must follow the approved Forest Glass design (photo hero with glass stats, light sheet, white rounded cards, deep green `#1F4D33` actions, lime `#B9F26B` highlights, neon coral `#FF5C7A` (`--sm-spark`) only for the AI (the ✨ button, Change my plan, Ask Soilmate, crops the AI added), orange `#FF9A3C` (`--sm-ripe`) for other moments (harvest-ready, Pick me!, celebrations), dark floating tab bar, Manrope). Read `docs/design-system.md` before building or changing any view, and check `/styleguide` (dev only) for what already exists. The app is responsive: phone styles are the default and must not change; tablet (640px+) and laptop (1024px+) layer on top with `min-width` queries using `$sm-bp-tablet` / `$sm-bp-wide`, and screens with a summary plus a list use `.sm-split` (see "Responsive layout" in the design doc).
  - **Reuse components first**: partials in `app/views/components/` and helpers in `app/helpers/ui_helper.rb` (`sm_icon`, `sm_pill`, `sm_progress`, `sm_avatar`). Don't re-create a card, pill, button, hero or task row with new markup.
  - **Tokens only**: no hard-coded hex colours, radii, shadows or font sizes in SCSS or inline styles. Use the CSS variables in `app/assets/stylesheets/config/_tokens.scss`, and add a token there if one is missing.
  - **New pattern used 3+ times = new component**: SCSS in `components/` (BEM with `sm-` prefix, imported in `components/_index.scss`), a partial whose header comment lists its locals, and a demo on `app/views/pages/styleguide.html.erb`.
  - Every page that isn't a tab (Today, My Space, Impact) starts with `components/back_link` (arrow, top left) to where the user came from (e.g. a new plan → My Space, a crop question → the crop).
  - Partials take plain values, not models, and do no queries or calculations. Bootstrap stays loaded and its variables are mapped to the palette, so forms (simple_form) and Bootstrap layout utilities are fine. New visual UI uses `sm-` components.

- **Confirm dialogs**: every `data-turbo-confirm` opens the Forest Glass dialog (SweetAlert2, pinned in `config/importmap.rb`, set up by `confirm_dialog_controller.js` on `<body>`); see "Confirm dialog" in `docs/design-system.md`.

- **JavaScript: Stimulus only** (controllers in `app/javascript/controllers/`, loaded via importmap). No inline `<script>` tags or jQuery. Add npm packages with `bin/importmap pin`.

- **Hero rings (glass stats) are only on Today.** Other screens use a short photo hero without rings and put their numbers in cards. The top bar is glass on the photo at every size and turns translucent green once the sheet scrolls under it (`topbar_controller.js`); it has no location pill ("Berlin • Balcony" couldn't be clicked).

- **Banner photo**: Today, My Space and Impact each have their own banner (`ScreensHelper::BANNER_PHOTOS`, change the file names there; Impact uses the cabbage, `landing-cabbage.jpg`); a space's own photo shows in its card on My Space. The Impact page puts every number in one "This season" card: picked vs expected as a donut (`components/donut`), then CO₂, groceries and plastic as icon rows (`impact_fact_items`, `components/fact_list`), and with several spaces a "Per space" fold (`ImpactCalculator`'s `by_space:`).

- **Bottom navigation on phones**: the dock (tab bar + AI button) slides away while scrolling down and comes back when scrolling up, like a phone browser's bar (`dock_controller.js` sets `data-hidden`; only phones below 640px react to it, in `components/_tabbar.scss`).
