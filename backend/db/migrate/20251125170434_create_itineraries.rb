class CreateItineraries < ActiveRecord::Migration[8.0]
  def change
    create_table :itineraries do |t|
      t.integer :user_id
      t.references :destination, null: false, foreign_key: true
      t.date :start_date
      t.date :end_date
      t.integer :total_budget

      t.timestamps
    end
  end
end
