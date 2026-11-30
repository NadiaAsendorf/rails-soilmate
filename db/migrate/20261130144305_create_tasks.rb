class CreateTasks < ActiveRecord::Migration[8.1]
  def change
    create_table :tasks do |t|
      t.references :plan, null: false, foreign_key: true
      t.references :planting, null: false, foreign_key: true
      t.string :title
      t.string :description
      t.string :tools_required
      t.string :kind
      t.date :due_on
      t.string :time_of_day
      t.string :priority
      t.integer :duration_min
      t.string :status

      t.timestamps
    end
  end
end
