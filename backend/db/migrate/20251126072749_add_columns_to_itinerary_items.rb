class AddColumnsToItineraryItems < ActiveRecord::Migration[8.0]
  def change
    add_column :itinerary_items, :meal_type, :string
    add_column :itinerary_items, :travel_time_minutes, :integer
  end
end
