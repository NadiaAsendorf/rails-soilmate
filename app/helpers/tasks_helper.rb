# How tasks look on their cards (Today and the crop page): badge, kind icon, guide steps.
module TasksHelper
  # Icon and label for the kind of task, shown on its card: [:droplet, "Watering"]
  TASK_KINDS = {
    "watering" => [:droplet, "Watering"], "maintenance" => [:wrench, "Maintenance"],
    "weather_alert" => [:cloud, "Weather"], "care" => [:sprout, "Care"],
    "harvest" => [:scissors, "Harvest"] # not a Task kind: picking tasks (Task#harvest?), orange
  }.freeze

  # Task badge: "Important" or "Weather alert" (amber). No time of day: it crowded the cards.
  # The form options for a "done" tick or button: ticking a task still to do plays a little
  # celebration before the page reloads (task_done_controller.js); undoing one doesn't.
  #   button_to url, ..., form: task_done_form(done)
  def task_done_form(done)
    return {} if done

    { data: { controller: "task-done", action: "submit->task-done#celebrate" } }
  end

  def task_badge(task)
    return ["Weather alert", :warn] if task.weather_alert?

    [nil, nil]
  end

  # Which colour and icon a task gets: its kind, or "harvest" for picking tasks (orange scissors)
  def task_kind_key(task)
    task.harvest? ? "harvest" : task.kind
  end

  def task_kind(task)
    TASK_KINDS.fetch(task_kind_key(task), TASK_KINDS["care"])
  end

  # Everything components/task_card needs for one task, so Today and the crop page
  # show tasks the same way: render "components/task_card", **task_card_locals(task)
  def task_card_locals(task)
    badge, badge_variant = task_badge(task)
    kind_icon, kind_label = task_kind(task)
    {
      title: task.title, description: task.description, minutes: task.duration_min, done: task.done?,
      badge: badge, badge_variant: badge_variant,
      kind: task_kind_key(task), kind_icon: kind_icon, kind_label: kind_label,
      tag: (planting_name(task.planting) if task.planting), tag_path: (planting_path(task.planting) if task.planting),
      toggle_url: task_path(task), toggle_params: { "task[status]" => (task.done? ? "pending" : "done") },
      steps: task_steps(task), photo: (crop_photo(task.planting.crop) if task.planting)
    }
  end

  # Locals for components/task_row (compact lists): "Today · 5 min", plus the space when asked.
  # show_day: false when the list is already grouped by day.
  def task_row_locals(task, show_space: false, show_day: true)
    meta = [(relative_day(task.due_on) if show_day), (pluralize(task.duration_min, "min") if task.duration_min),
            (task.plan.space.name if show_space)].compact.join(" · ")
    task_card_locals(task).slice(:title, :description, :done, :kind, :kind_icon, :kind_label, :steps,
                                 :toggle_url, :toggle_params)
                          .merge(meta: meta)
  end

  # Today's Missed rows: the crop's photo instead of the kind icon, its name as a tag, and "open=missed"
  # sent with the tick so the fold stays open after the page reloads (TasksController#update). Ticking is the
  # only action.
  def missed_row_locals(task, show_space: false)
    locals = task_row_locals(task, show_space: show_space)
    card = task_card_locals(task)
    locals.merge(photo: card[:photo], tag: card[:tag],
                 toggle_params: locals[:toggle_params].to_h.merge("open" => "missed"))
  end

  # A task's guide steps as plain values for components/task_card (already in position order)
  def task_steps(task)
    return shopping_steps(task.plan) if task.supplies?

    task.guide_steps.map do |step|
      { title: step.title, body: step.body, callout: step.callout_text, warning: step.warning? }
    end
  end

  private

  # The supplies task's steps: the plan's shopping list as it is now (one step per thing to buy, like My Space),
  # not the text saved when the plan was made, so a changed plan shows what it needs now
  def shopping_steps(plan)
    list = ShoppingList.for_plan(plan).call
    (list[:plants] + list[:supplies]).map { |item| { title: item[:name], body: item[:amount], callout: item[:note] } } +
      [{ title: "Skip what you already have", body: "The same list is on My Space, under Shopping list." }]
  end
end
