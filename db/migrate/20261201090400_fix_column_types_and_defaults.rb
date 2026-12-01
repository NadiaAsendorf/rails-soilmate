class FixColumnTypesAndDefaults < ActiveRecord::Migration[8.1]
  def up
    change_column :plantings, :area_m2, :decimal, precision: 6, scale: 2
    change_column :crops, :sun_hours_min, :decimal, precision: 3, scale: 1
    add_column :crops, :plastic_g_per_kg, :integer

    # Tasks like "strong wind tonight" are not tied to one planting
    change_column_null :tasks, :planting_id, true
    change_column :tasks, :description, :text
    change_column_default :tasks, :status, "pending"
    change_column_default :tasks, :kind, "care"
    change_column_default :tasks, :priority, "normal"

    change_column :guide_steps, :body, :text
    change_column :guide_steps, :callout_text, :text
  end

  def down
    change_column :guide_steps, :callout_text, :string
    change_column :guide_steps, :body, :string

    change_column_default :tasks, :priority, nil
    change_column_default :tasks, :kind, nil
    change_column_default :tasks, :status, nil
    change_column :tasks, :description, :string
    change_column_null :tasks, :planting_id, false

    remove_column :crops, :plastic_g_per_kg
    change_column :crops, :sun_hours_min, :integer
    change_column :plantings, :area_m2, :integer
  end
end
