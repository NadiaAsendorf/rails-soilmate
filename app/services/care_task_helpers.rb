# Small builders shared by CareTaskRules and StartTasks: a task as a hash (saved later by
# CareTaskPlanner) and one step of its guide.
module CareTaskHelpers
  DEFAULTS = { kind: "care", priority: "normal", time_of_day: "morning", duration_min: 10 }.freeze

  private

  # options: steps (required, built with #step), kind, priority, duration_min, time_of_day (see DEFAULTS)
  def task_for(planting, title, due_on, description, **options)
    DEFAULTS.merge(options).merge(planting: planting, title: title, description: description, due_on: due_on)
  end

  def step(title, body, tip: nil, warning: nil)
    callout_kind = if tip then "tip"
                   elsif warning then "warning"
                   end
    { title: title, body: body, callout_kind: callout_kind, callout_text: tip || warning }
  end
end
