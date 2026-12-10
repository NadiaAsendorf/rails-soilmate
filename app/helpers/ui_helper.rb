# Small building blocks of the Forest Glass design system.
# Bigger pieces (cards, hero, tab bar...) are partials in app/views/components.
# See docs/design-system.md and /styleguide (development only).
module UiHelper
  # Stroke icons drawn for the design (24x24, round caps). Add new ones here
  # in the same style instead of mixing in another icon set.
  ICONS = {
    sprout:
      '<path d="M12 20v-8"/>' \
      '<path d="M12 12c0-4-3-6-7-6 0 4 3 6 7 6z"/>' \
      '<path d="M12 12c0-4 3-6 7-6 0 4-3 6-7 6z"/>',
    building:
      '<rect x="5" y="3" width="14" height="18" rx="1"/>' \
      '<path d="M9 7h1M14 7h1M9 11h1M14 11h1M9 15h1M14 15h1"/>',
    bell: '<path d="M6 8a6 6 0 0 1 12 0c0 7 3 9 3 9H3s3-2 3-9"/><path d="M10.3 21a1.94 1.94 0 0 0 3.4 0"/>',
    checklist: '<path d="M3 6l2 2 3-3M3 13l2 2 3-3"/><path d="M12 6h9M12 13h9M12 19h9"/>',
    check: '<path d="M5 12l5 5 9-10"/>',
    clock: '<circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/>',
    arrow: '<path d="M7 17L17 7M9 7h8v8"/>',
    arrow_right: '<path d="M5 12h14M13 6l6 6-6 6"/>',
    arrow_left: '<path d="M19 12H5M11 6l-6 6 6 6"/>',
    chevron_down: '<path d="M6 9l6 6 6-6"/>', # a dropdown's arrow (.sm-select)
    snowflake: '<path d="M12 2v20M4 7l16 10M20 7L4 17"/><path d="M9 4l3 2 3-2M9 20l3-2 3 2"/>',
    heart: '<path d="M12 20s-7-4.5-7-10a4 4 0 0 1 7-2.6A4 4 0 0 1 19 10c0 5.5-7 10-7 10z"/>',
    bowl: '<path d="M3 11h18a9 9 0 0 1-18 0z"/><path d="M8 7c0-2 2-2 2-4M13 7c0-2 2-2 2-4"/>',
    sparkles:
      '<path d="M11 3l1.8 4.7 4.7 1.8-4.7 1.8L11 16l-1.8-4.7L4.5 9.5l4.7-1.8z"/>' \
      '<path d="M18.5 14l.8 2.2 2.2.8-2.2.8-.8 2.2-.8-2.2-2.2-.8 2.2-.8z"/>',
    calendar: '<rect x="3" y="5" width="18" height="16" rx="2"/><path d="M3 10h18M8 3v4M16 3v4"/>',
    home: '<path d="M3 21V10l9-7 9 7v11z"/><path d="M8 21v-8h8v8M12 13v8"/>',
    trending: '<path d="M3 17l5-5 4 3 8-8"/><path d="M15 7h5v5"/>',
    camera: '<path d="M4 8h3l2-3h6l2 3h3v11H4z"/><circle cx="12" cy="13" r="3.5"/>',
    plus: '<circle cx="12" cy="12" r="9"/><path d="M12 8v8M8 12h8"/>',
    close: '<path d="M6 6l12 12M18 6L6 18"/>',
    # Cloud with an arrow going up (photo upload)
    upload: '<path d="M7 18a4.5 4.5 0 0 1-.6-8.96A6 6 0 0 1 18 9a4 4 0 0 1 .5 7.97"/><path d="M12 12v8M9 15l3-3 3 3"/>',
    # Space facts: size and sun
    ruler: '<rect x="3" y="8" width="18" height="8" rx="1"/><path d="M7 8v3M11 8v4M15 8v3M19 8v4"/>',
    sun:
      '<circle cx="12" cy="12" r="4"/>' \
      '<path d="M12 2v2M12 20v2M4.9 4.9l1.4 1.4M17.7 17.7l1.4 1.4M2 12h2M20 12h2M4.9 19.1l1.4-1.4M17.7 6.3l1.4-1.4"/>',
    # Impact savings: CO₂ (leaf), money (coin), plastic (bag)
    leaf: '<path d="M5 19c0-8 6-14 15-14 0 9-6 15-14 15"/><path d="M5 19l7-7"/>',
    coin: '<circle cx="12" cy="12" r="9"/><path d="M15 9.5a3 3 0 1 0 0 5M8 11h5M8 13h5"/>',
    bag: '<path d="M6 8h12l-1 12H7z"/><path d="M9 8V6a3 3 0 0 1 6 0v2"/>',
    basket: '<path d="M3 10h18l-2 10H5z"/><path d="M8 10l3-6M16 10l-3-6M9 14v3M15 14v3"/>',
    # Icon buttons: edit, delete, open the chat
    pencil: '<path d="M4 20h4L19 9l-4-4L4 16z"/><path d="M13.5 6.5l4 4"/>',
    trash: '<path d="M4 7h16M9 7V4h6v3M6 7l1 13h10l1-13"/><path d="M10 11v6M14 11v6"/>',
    chat: '<path d="M4 5h16v11H9l-5 4z"/>',
    # Task kinds (TasksHelper#task_kind): watering, maintenance, weather
    droplet: '<path d="M12 3s6 6.5 6 11a6 6 0 0 1-12 0c0-4.5 6-11 6-11z"/>',
    wrench: '<path d="M14.7 6.3a1 1 0 0 0 0 1.4l1.6 1.6a1 1 0 0 0 1.4 0l3.77-3.77a6 6 0 0 1-7.94 7.94' \
            'l-6.91 6.91a2.12 2.12 0 0 1-3-3l6.91-6.91a6 6 0 0 1 7.94-7.94l-3.76 3.76z"/>',
    scissors: '<circle cx="6" cy="6" r="3"/><circle cx="6" cy="18" r="3"/><path d="M8.1 8.1L20 20M8.1 15.9L20 4"/>',
    cloud: '<path d="M7 19a5 5 0 0 1-.6-9.96A6 6 0 0 1 18 10a4.5 4.5 0 0 1 0 9z"/>',
    # Weather card (WeatherNow), with :sun and :cloud above: sun behind a cloud, rain, snow, thunderstorm, fog
    cloud_sun: '<path d="M10 4.5V3M4.6 6.6l-1-1M3.5 12H2M15.4 6.6l1-1"/>' \
               '<path d="M6.3 11a4 4 0 0 1 7.4-2.4"/>' \
               '<path d="M9 20a4 4 0 0 1-.5-7.97A5 5 0 0 1 18 12a3.5 3.5 0 0 1 0 8z"/>',
    rain: '<path d="M7 15a5 5 0 0 1-.6-9.96A6 6 0 0 1 18 6a4.5 4.5 0 0 1 0 9z"/>' \
          '<path d="M8 18l-1 3M12 18l-1 3M16 18l-1 3"/>',
    snow: '<path d="M7 15a5 5 0 0 1-.6-9.96A6 6 0 0 1 18 6a4.5 4.5 0 0 1 0 9z"/>' \
          '<path d="M8 19h.01M12 19h.01M16 19h.01M10 22h.01M14 22h.01"/>',
    storm: '<path d="M7 15a5 5 0 0 1-.6-9.96A6 6 0 0 1 18 6a4.5 4.5 0 0 1 0 9"/>' \
           '<path d="M13 12l-3 5h4l-3 5"/>',
    fog: '<path d="M7 13a5 5 0 0 1-.6-9.96A6 6 0 0 1 18 4a4.5 4.5 0 0 1 0 9"/>' \
         '<path d="M4 17h16M6 21h12"/>',
    alert: '<path d="M12 3L2 20h20z"/><path d="M12 10v4M12 17.5v.01"/>',
    thermometer: '<path d="M14 14.8V5a2 2 0 0 0-4 0v9.8a4 4 0 1 0 4 0z"/><path d="M12 9v7"/>'
  }.freeze

  # <%= sm_icon :bell %>  /  <%= sm_icon :check, size: 15, stroke: 3 %>
  # Decorative by default; pass label: "..." when the icon is the only content.
  def sm_icon(name, size: 18, stroke: 2, label: nil)
    paths = ICONS.fetch(name.to_sym) { raise ArgumentError, "Unknown icon :#{name}. Add it to UiHelper::ICONS." }
    a11y = label ? { role: "img", 'aria-label': label } : { 'aria-hidden': "true" }
    content_tag(:svg, paths.html_safe, width: size, height: size, viewBox: "0 0 24 24", fill: "none",
                                       stroke: "currentColor", 'stroke-width': stroke, 'stroke-linecap': "round",
                                       'stroke-linejoin': "round", class: "sm-icon", **a11y)
  end

  # <%= sm_pill "Important", variant: :warn %>
  # variants: nil (soft green), :pop (lime), :spark (coral, the AI only), :ripe (orange: harvest-ready,
  # celebrations), :warn (amber), :solid (dark green), :outline
  # sizes: nil, :sm, :md
  def sm_pill(text, variant: nil, size: nil, tag: :span)
    classes = ["sm-pill"]
    classes << "sm-pill--#{variant}" if variant
    classes << "sm-pill--#{size}" if size
    content_tag(tag, text, class: classes.join(" "))
  end

  # <%= sm_progress 70, label: "Daily tasks progress" %>
  def sm_progress(percent, label:, thin: false)
    percent = percent.to_i.clamp(0, 100)
    content_tag(:div, class: ["sm-progress", ("sm-progress--thin" if thin)].compact.join(" "),
                      role: "progressbar", 'aria-label': label, 'aria-valuenow': percent,
                      'aria-valuemin': 0, 'aria-valuemax': 100) do
      content_tag(:div, "", class: "sm-progress__fill", style: "width: #{percent}%")
    end
  end

  # <%= sm_avatar current_user.first_name %> shows the first letter on lime.
  def sm_avatar(name, size: nil)
    initial = name.to_s.strip.first.presence&.upcase || "?"
    classes = ["sm-avatar", ("sm-avatar--#{size}" if size)].compact.join(" ")
    content_tag(:span, initial, class: classes, role: "img", 'aria-label': "#{name.presence || 'Your'} profile")
  end

  # Items for the bottom tab bar. My Space goes to the user's space, or to
  # "add a space" when they don't have one yet.
  def sm_tab_items
    my_space_path = current_space ? space_path(current_space) : new_space_path
    [
      { label: "Today",    icon: :calendar, path: today_path },
      { label: "My Space", icon: :home,     path: my_space_path },
      { label: "Impact",   icon: :trending, path: impact_path }
    ]
  end

  # Where the floating AI button sends its POST: start or reopen a general chat.
  def sm_ai_path
    chats_path
  end
end
