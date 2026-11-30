class CreateGuideSteps < ActiveRecord::Migration[8.1]
  def change
    create_table :guide_steps do |t|
      t.references :task, null: false, foreign_key: true
      t.integer :position
      t.string :title
      t.string :body
      t.string :callout_kind
      t.string :callout_text

      t.timestamps
    end
  end
end
