# Texts, icons and links for the notifications from NotificationFeed.
# Each notification becomes { icon:, title:, body:, link_text:, path: } for notifications/_notification.
module NotificationsHelper
  # The colour rule: every kind of notification always has the same colour, so people learn
  # to recognise them at a glance. The colour paints the icon and the label.
  # The CSS for each colour is in pages/_notifications.scss.
  # A new kind of notification needs a colour here (a spec checks every kind has one).
  TONES = {
    weather_alert: :blue,      # Weather            --sm-info-*
    ready_to_harvest: :green,  # Ready to pick      --sm-accent-*
    todays_tasks: :red,        # Today's care       --sm-danger-*
    missed_tasks: :red,        # Missed             --sm-danger-*
    weekly_harvest: :yellow,   # Your impact        --sm-warn-*
    crops_to_review: :terracotta # Admin review    --sm-admin-* (admins only, like the review dialog)
  }.freeze

  def notification_tone(kind)
    TONES.fetch(kind)
  end

  def notification_content(notification)
    case notification[:kind]
    when :weather_alert then weather_alert_content(notification[:task])
    when :missed_tasks then missed_tasks_content(notification[:count])
    when :ready_to_harvest then ready_to_harvest_content(notification[:planting])
    when :todays_tasks then todays_tasks_content(notification[:count], notification[:minutes])
    when :weekly_harvest then weekly_harvest_content(notification[:weight_g], notification[:co2_saved_g])
    when :crops_to_review then crops_to_review_content(notification[:names])
    end
  end

  # When a notification appeared. Today: how long ago ("now", "15m ago", "2h ago").
  # Earlier days are already under their day heading, so just the clock time ("18:30").
  def notification_time(at, now: Time.current)
    return at.strftime("%H:%M") unless at.to_date == now.to_date

    ago = now - at
    if ago < 1.minute then "now"
    elsif ago < 1.hour then "#{(ago / 1.minute).floor}m ago"
    else "#{(ago / 1.hour).floor}h ago"
    end
  end

  # Heading for a day of notifications: "Today", "Yesterday", then "Mon 5 Apr"
  def notification_day_heading(date, today: Date.today)
    return "Today" if date == today
    return "Yesterday" if date == today - 1

    date.strftime("%a %-d %b")
  end

  private

  # Short texts: a category label, the title says what happened, the body one useful detail.
  # link_text is read by screen readers at the end of the card (the whole card is the link).

  # "Frost tonight" + what to do, from the weather alert task. Label: "Berlin weather"
  def weather_alert_content(task)
    city = task.plan.space.city.to_s.split(",").first # "Lisbon, Portugal" -> "Lisbon"
    { icon: :alert, label: "#{city} weather", title: task.title,
      body: task.description.presence || "Check on your plants before the weather changes.",
      link_text: "See what to do", path: task_path(task) }
  end

  # "2 tasks waiting": opens Today's Missed card, already unfolded
  def missed_tasks_content(count)
    { icon: :clock, label: "Missed", title: "#{pluralize(count, 'task')} waiting",
      body: "Left over from the last few days.",
      link_text: "See the missed tasks", path: today_path(open: "missed", anchor: "missed") }
  end

  # "Cherry tomato is ready to pick", with a link that preselects the crop in the harvest form
  def ready_to_harvest_content(planting)
    { icon: :sprout, label: "Ready to pick", title: "#{planting_name(planting)} is ready to pick",
      body: "#{planting.plan.space.name} · log the harvest to see your impact.",
      link_text: "Log harvest", path: new_harvest_path(planting_id: planting.id) }
  end

  # "3 care tasks today" + about how long they take
  def todays_tasks_content(count, minutes)
    { icon: :checklist, label: "Today's care", title: "#{pluralize(count, 'care task')} today",
      body: minutes.positive? ? "About #{minutes} min in total." : "A few small things for your plants.",
      link_text: "See today's tasks", path: today_path(anchor: "todays-tasks") }
  end

  # "640 g harvested this week" + the CO2 it saved
  def weekly_harvest_content(weight_g, co2_saved_g)
    body = co2_saved_g.positive? ? "That saved about #{grams_short(co2_saved_g)} of CO₂." : "Keep it up!"
    { icon: :trending, label: "Your impact", title: "#{grams_short(weight_g)} harvested this week",
      body: body, link_text: "See your recent pickings", path: impact_path(anchor: "recent-pickings") }
  end

  # Admins: "2 new crops to check". Opens the review dialog, even after "Later" (review_crops=1).
  def crops_to_review_content(names)
    { icon: :sprout, label: "Admin review", title: "#{pluralize(names.size, 'new crop')} to check",
      body: "Added by the AI: #{names.to_sentence}.", link_text: "Review them", path: root_path(review_crops: 1) }
  end
end
