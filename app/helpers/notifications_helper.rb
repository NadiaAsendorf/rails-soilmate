# Texts, icons and links for the notifications from NotificationFeed.
# Each notification becomes { icon:, title:, body:, link_text:, path: } for notifications/_notification.
module NotificationsHelper
  def notification_content(notification)
    case notification[:kind]
    when :weather_alert then weather_alert_content(notification[:task])
    when :missed_tasks then missed_tasks_content(notification[:count])
    when :ready_to_harvest then ready_to_harvest_content(notification[:planting])
    when :todays_tasks then todays_tasks_content(notification[:count], notification[:minutes])
    when :weekly_harvest then weekly_harvest_content(notification[:weight_g], notification[:co2_saved_g])
    end
  end

  # When a notification appeared, short and friendly: "Just now", "3 hours ago", "2 days ago"
  def notification_time(at, now: Time.current)
    return "Just now" if at > now - 1.minute

    "#{distance_of_time_in_words(at, now)} ago"
  end

  private

  # "Frost tonight" + what to do, from the weather alert task
  def weather_alert_content(task)
    { icon: :bell, title: task.title,
      body: task.description.presence || "Check on your plants before the weather changes.",
      link_text: "See what to do", path: task_path(task) }
  end

  # "2 tasks waiting from the last days"
  def missed_tasks_content(count)
    { icon: :clock, title: "#{pluralize(count, 'task')} waiting from the last days",
      body: "Catch up when you can: your plants will thank you.",
      link_text: "Open Today", path: today_path }
  end

  # "Your cherry tomato may be ready to pick", with a link that preselects the crop in the harvest form
  def ready_to_harvest_content(planting)
    { icon: :sprout, title: "Your #{planting_name(planting).downcase} may be ready to pick",
      body: "In #{planting.plan.space.name}. Log the harvest to see your impact.",
      link_text: "Log harvest", path: new_harvest_path(planting_id: planting.id) }
  end

  # "3 care tasks today" + about how long they take
  def todays_tasks_content(count, minutes)
    { icon: :checklist, title: "#{pluralize(count, 'care task')} today",
      body: minutes.positive? ? "About #{minutes} minutes in total." : "A few small things for your plants.",
      link_text: "Open Today", path: today_path }
  end

  # "This week you harvested 640 g" + the CO2 it saved
  def weekly_harvest_content(weight_g, co2_saved_g)
    body = co2_saved_g.positive? ? "That saved about #{grams_short(co2_saved_g)} of CO₂. Keep it up!" : "Keep it up!"
    { icon: :trending, title: "This week you harvested #{grams_short(weight_g)}",
      body: body, link_text: "See your impact", path: impact_path }
  end
end
