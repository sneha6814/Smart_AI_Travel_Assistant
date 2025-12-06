class AddColumnsToRestaurants < ActiveRecord::Migration[8.0]
  def change
    add_column :restaurants, :opening_hours, :string
  end
end
