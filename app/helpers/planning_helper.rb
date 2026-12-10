# Planning a space: the crop picker and the shopping list as plain values for the components.
module PlanningHelper
  # "Change my plan", "Add or remove crops", "Add your first crop": always a planning chat, never the plain
  # plan form. It reopens the plan's chat (chat, from MySpaceOverview), starts one for a plan made without a
  # chat (plan_id: approving there updates the plan), or plans the space from scratch when there's no plan.
  def plan_chat_button(space, plan, chat, classes, &)
    content = capture(&)
    return link_to(content, chat_path(chat), class: classes) if chat
    return button_to(space_planning_chats_path(space, plan_id: plan.id), class: classes) { content } if plan

    button_to(space_planning_chats_path(space), class: classes,
                                                data: { turbo_submits_with: "Soilmate is planning…" }) { content }
  end

  # CropChoices as plain values for components/crop_picker
  def crop_picker_groups(choices)
    choices.map do |group|
      { label: group[:label],
        crops: group[:crops].map do |choice|
          { id: choice[:crop].id, name: choice[:crop].name, reason: choice[:reason], liked: choice[:liked] }
        end }
    end
  end

  # A new crop from the AI in a proposal: "Malabar Spinach (Bertalha)", or just the name when the
  # local name is the same or missing
  def new_crop_name(crop)
    local = crop["local_name"].to_s.strip
    return crop["name"] if local.blank? || local.casecmp?(crop["name"].to_s)

    "#{crop['name']} (#{local})"
  end

  # The data for the Approve button's form: the dialog (confirm_dialog_controller.js) says what happens
  # to the space's current plan, then shows a spinner while the new one is saved.
  # _top: from the laptop side panel, Today replaces the whole page instead of loading inside the panel.
  # In the chat of the running plan ("Change my plan") approving updates that plan instead (PlanUpdater).
  def approval_confirm_data(message)
    return update_confirm_data(message.chat.plan) if ProposalApproval.new(message).updating?

    space = message.chat.space
    current = space.plans.active.first
    text = "Soilmate saves the plan and writes your first tasks for #{space.name}."
    if current
      text += " Your current plan “#{current.title}” will be archived: its open tasks stop, " \
              "and your harvests stay in your Impact."
    end
    { turbo_frame: "_top", turbo_confirm: text, confirm_title: "Start this plan?",
      confirm_button: "Yes, start it", confirm_cancel: "Not yet", confirm_loading: "Planting your plan…" }
  end

  def update_confirm_data(plan)
    text = "Soilmate updates “#{plan.title}”: the crops you keep growing stay as they are, new crops get " \
           "their first tasks, and crops you took out stop getting tasks (their harvests stay in your Impact)."
    { turbo_frame: "_top", turbo_confirm: text, confirm_title: "Update your plan?",
      confirm_button: "Yes, update it", confirm_cancel: "Not yet", confirm_loading: "Updating your plan…" }
  end

  # A ShoppingList as fact list rows (components/fact_list): seeds and plants first, then supplies
  def shopping_list_items(list)
    list[:plants].map { |item| { icon: :sprout, label: item[:name], value: item[:amount], note: item[:note] } } +
      list[:supplies].map { |item| { icon: :bag, label: item[:name], value: item[:amount], note: item[:note] } }
  end
end
