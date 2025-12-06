class AddCheckInOutToHotels < ActiveRecord::Migration[8.0]
  def change
    add_column :hotels, :check_in_time, :string
    add_column :hotels, :check_out_time, :string
  end
end
