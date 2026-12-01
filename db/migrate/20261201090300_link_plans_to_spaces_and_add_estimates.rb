class LinkPlansToSpacesAndAddEstimates < ActiveRecord::Migration[8.1]
  def change
    # A plan belongs to a space; its user is plan.space.user
    remove_reference :plans, :user, null: false, foreign_key: true, index: true
    add_reference :plans, :space, null: false, foreign_key: true

    add_column :plans, :estimated_harvest_g, :integer
    add_column :plans, :estimated_co2_saved_g, :integer
    add_column :plans, :estimated_money_saved_cents, :integer
    add_column :plans, :estimated_plastic_saved_g, :integer
    add_column :plans, :estimated_veg_share_percent, :integer

    change_column_default :plans, :status, from: nil, to: "active"
    change_column :plans, :summary, :text
  end
end
