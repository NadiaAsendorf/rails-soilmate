# A space can be grown in several ways at once (e.g. pots and a raised bed), so the single
# growing_method becomes a list. Each space keeps the method it had.
class ChangeSpacesGrowingMethodToGrowingMethods < ActiveRecord::Migration[8.1]
  def up
    add_column :spaces, :growing_methods, :string, array: true, default: [], null: false
    execute "UPDATE spaces SET growing_methods = ARRAY[growing_method] WHERE growing_method IS NOT NULL"
    remove_column :spaces, :growing_method
  end

  def down
    add_column :spaces, :growing_method, :string
    execute "UPDATE spaces SET growing_method = growing_methods[1]"
    remove_column :spaces, :growing_methods
  end
end
