# How tasks look on their cards (Today and the crop page): badge, kind icon, guide steps.
module TasksHelper
  # Icon and label for the kind of task, shown on its card: [:droplet, "Watering"]
  TASK_KINDS = {
    "watering" => [:droplet, "Watering"], "maintenance" => [:scissors, "Maintenance"],
    "weather_alert" => [:cloud, "Weather"], "care" => [:sprout, "Care"]
  }.freeze

  # Task badge: "Important" (amber) or the time of day ("Evening")
  def task_badge(task)
    return ["Weather alert", :warn] if task.weather_alert?
    return ["Important", :warn] if task.important?
    return [task.time_of_day.humanize, nil] if task.time_of_day.present? && !task.anytime?

    [nil, nil]
  end

  def task_kind(task)
    TASK_KINDS.fetch(task.kind, TASK_KINDS["care"])
  end

  # Everything components/task_card needs for one task, so Today and the crop page
  # show tasks the same way: render "components/task_card", **task_card_locals(task)
  def task_card_locals(task)
    badge, badge_variant = task_badge(task)
    kind_icon, kind_label = task_kind(task)
    {
      title: task.title, description: task.description, minutes: task.duration_min, done: task.done?,
      badge: badge, badge_variant: badge_variant, kind: task.kind, kind_icon: kind_icon, kind_label: kind_label,
      tag: (planting_name(task.planting) if task.planting), tag_path: (planting_path(task.planting) if task.planting),
      toggle_url: task_path(task), toggle_params: { "task[status]" => (task.done? ? "pending" : "done") },
      steps: task_steps(task), photo: (crop_photo(task.planting.crop) if task.planting)
    }
  end

  # Locals for components/task_row (compact lists): "Today · 5 min", plus the space when asked
  def task_row_locals(task, show_space: false)
    meta = [relative_day(task.due_on), (pluralize(task.duration_min, "min") if task.duration_min),
            (task.plan.space.name if show_space)].compact.join(" · ")
    task_card_locals(task).slice(:title, :description, :done, :kind, :kind_icon, :kind_label, :steps,
                                 :toggle_url, :toggle_params).merge(meta: meta)
  end

  # A task's guide steps as plain values for components/task_card (already in position order)
  def task_steps(task)
    task.guide_steps.map do |step|
      { title: step.title, body: step.body, callout: step.callout_text, warning: step.warning? }
    end
  end
end
