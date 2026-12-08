# When the gardener approved a plan proposal. "Change my plan" reopens an approved planning chat,
# so a newer proposal there can be approved too; this tells which one is already saved.
class AddApprovedAtToMessages < ActiveRecord::Migration[8.1]
  def up
    add_column :messages, :approved_at, :datetime

    # Chats approved before this column existed: their newest proposal is the approved one
    execute <<~SQL
      UPDATE messages SET approved_at = plans.created_at
      FROM chats, plans
      WHERE messages.chat_id = chats.id AND chats.plan_id = plans.id
        AND messages.id = (SELECT MAX(m.id) FROM messages m WHERE m.chat_id = chats.id AND m.proposal IS NOT NULL)
    SQL
  end

  def down
    remove_column :messages, :approved_at
  end
end
