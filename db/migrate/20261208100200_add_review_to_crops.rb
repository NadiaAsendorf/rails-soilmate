# Crops suggested by the AI wait for a review by an admin (status "pending").
# source: "catalog" (seeded, offered everywhere) or "ai" (offered only in its regions).
class AddReviewToCrops < ActiveRecord::Migration[8.1]
  def change
    add_column :crops, :status, :string, null: false, default: "approved"
    add_column :crops, :source, :string, null: false, default: "catalog"
    add_reference :crops, :suggested_by, foreign_key: { to_table: :users }
    add_column :users, :admin, :boolean, null: false, default: false
  end
end
