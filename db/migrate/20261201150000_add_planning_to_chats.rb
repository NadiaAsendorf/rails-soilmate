# A "planning" chat is where Soilmate proposes a plan for a space and the
# gardener refines it before approving. Each proposal is stored as JSON on
# the assistant message that made it, so approving uses exactly what was shown.
class AddPlanningToChats < ActiveRecord::Migration[8.1]
  def change
    add_column :chats, :kind, :string, null: false, default: "question"
    add_reference :chats, :space, foreign_key: true          # the space being planned
    add_reference :chats, :plan, foreign_key: true           # set once a proposal is approved

    add_column :messages, :proposal, :jsonb
  end
end
