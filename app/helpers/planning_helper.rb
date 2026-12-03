# Planning a space: the crop picker and the shopping list as plain values for the components.
module PlanningHelper
  # CropChoices as plain values for components/crop_picker
  def crop_picker_groups(choices)
    choices.map do |group|
      { label: group[:label],
        crops: group[:crops].map do |choice|
          { id: choice[:crop].id, name: choice[:crop].name, reason: choice[:reason], liked: choice[:liked] }
        end }
    end
  end

  # A ShoppingList as fact list rows (components/fact_list): seeds and plants first, then supplies
  def shopping_list_items(list)
    list[:plants].map { |item| { icon: :sprout, label: item[:name], value: item[:amount], note: item[:note] } } +
      list[:supplies].map { |item| { icon: :bag, label: item[:name], value: item[:amount], note: item[:note] } }
  end
end
