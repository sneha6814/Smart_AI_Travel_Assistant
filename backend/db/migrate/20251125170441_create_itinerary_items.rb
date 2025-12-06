class CreateItineraryItems < ActiveRecord::Migration[8.0]
  def change
    create_table :itinerary_items do |t|
      t.references :itinerary, null: false, foreign_key: true
      t.string :item_type
      t.integer :item_id
      t.integer :day_number
      t.string :time
      t.text :notes

      t.timestamps
    end
  end
end
