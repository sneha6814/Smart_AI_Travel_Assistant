class CreateDestinations < ActiveRecord::Migration[8.0]
  def change
    create_table :destinations do |t|
      t.string :name
      t.string :country
      t.text :description
      t.integer :average_budget
      t.string :best_season
      t.float :latitude
      t.float :longitude

      t.timestamps
    end
  end
end
