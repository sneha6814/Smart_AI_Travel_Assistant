# db/migrate/xxxx_add_details_to_itineraries.rb
class AddDetailsToItineraries < ActiveRecord::Migration[7.0]
  def change
    add_column :itineraries, :details, :jsonb, default: {}
  end
end
