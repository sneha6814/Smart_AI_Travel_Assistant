class CreateRestaurants < ActiveRecord::Migration[8.0]
  def change
    create_table :restaurants do |t|
      t.references :destination, null: false, foreign_key: true
      t.string :name
      t.string :address
      t.string :cuisine_type
      t.integer :average_cost
      t.float :rating
      t.float :latitude
      t.float :longitude

      t.timestamps
    end
  end
end
