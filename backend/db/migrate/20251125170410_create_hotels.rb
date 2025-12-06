class CreateHotels < ActiveRecord::Migration[8.0]
  def change
    create_table :hotels do |t|
      t.references :destination, null: false, foreign_key: true
      t.string :name
      t.string :address
      t.float :rating
      t.integer :price_per_night
      t.text :amenities
      t.float :latitude
      t.float :longitude

      t.timestamps
    end
  end
end
