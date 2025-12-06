class AddColumnsToAttractions < ActiveRecord::Migration[8.0]
  def change
    add_column :attractions, :duration_minutes, :integer
    add_column :attractions, :best_time, :string
  end
end
