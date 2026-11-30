class CreatePlans < ActiveRecord::Migration[8.1]
  def change
    create_table :plans do |t|
      t.references :user, null: false, foreign_key: true
      t.string :title
      t.string :summary
      t.date :starts_on
      t.string :status

      t.timestamps
    end
  end
end
