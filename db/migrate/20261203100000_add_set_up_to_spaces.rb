# How the user grows in their space (pots, raised bed...), so plans and alerts fit the real set-up.
# All optional: existing spaces keep working. Values are checked by enums in Space.
class AddSetUpToSpaces < ActiveRecord::Migration[8.1]
  def change
    add_column :spaces, :growing_method, :string
    add_column :spaces, :soil_depth, :string
    add_column :spaces, :covered, :boolean # does a roof keep the rain off? nil = not sure
    add_column :spaces, :wind, :string
    add_column :spaces, :water_access, :string

    # How deep the soil must be for the crop's roots (cm), e.g. carrots 30
    add_column :crops, :min_depth_cm, :integer
  end
end
