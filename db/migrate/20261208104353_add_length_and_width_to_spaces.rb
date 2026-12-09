# The space's two sides (metres), so My Space can draw it to scale (the live garden card).
# Both optional: without them the drawing works the sides out from the area (Space#length_and_width).
class AddLengthAndWidthToSpaces < ActiveRecord::Migration[8.1]
  def change
    add_column :spaces, :length_m, :decimal, precision: 5, scale: 2
    add_column :spaces, :width_m, :decimal, precision: 5, scale: 2
  end
end
