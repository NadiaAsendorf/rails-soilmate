# A space can only have one active plan (the one Today, My Space and the chat use).
class AddOneActivePlanPerSpace < ActiveRecord::Migration[8.1]
  def up
    # Existing databases may already have several active plans in a space:
    # keep the newest one active and archive the others.
    execute <<~SQL
      UPDATE plans SET status = 'archived'
      WHERE status = 'active'
        AND id NOT IN (
          SELECT DISTINCT ON (space_id) id FROM plans
          WHERE status = 'active'
          ORDER BY space_id, created_at DESC, id DESC
        )
    SQL

    add_index :plans, :space_id, unique: true, where: "status = 'active'",
                                 name: "index_plans_one_active_per_space"
  end

  def down
    remove_index :plans, name: "index_plans_one_active_per_space"
  end
end
