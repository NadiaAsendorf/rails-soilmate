# Today's task cards beyond the shared one (TasksHelper#task_card_locals).
module TodayHelper
  # Locals for components/crop_task_card: one card for a crop's tasks on Today (TodayOverview's crops:).
  # The crop is the title; each kind's icon once in the corner; each task keeps its own tick and steps.
  def crop_task_card_locals(tasks)
    planting = tasks.first.planting
    cards = tasks.map { |task| task_card_locals(task) }
    {
      title: planting_name(planting), tag_path: planting_path(planting), photo: crop_photo(planting.crop),
      minutes: tasks.sum { |task| task.duration_min.to_i }, done: tasks.all?(&:done?),
      kinds: cards.map { |card| card.values_at(:kind, :kind_icon, :kind_label) }.uniq,
      tasks: cards.map { |card| card.slice(:title, :description, :minutes, :done, :toggle_url, :toggle_params, :steps) }
    }
  end
end
