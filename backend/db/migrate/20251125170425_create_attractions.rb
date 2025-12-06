class CreateAttractions < ActiveRecord::Migration[8.0]
  def change
    create_table :attractions do |t|
      t.references :destination, null: false, foreign_key: true
      t.string :name
      t.string :category
      t.text :description
      t.integer :ticket_price
      t.string :opening_hours
      t.float :latitude
      t.float :longitude

      t.timestamps
    end
  end
end
