class CreateUserInteractions < ActiveRecord::Migration[8.0]
  def change
    create_table :user_interactions do |t|
      t.integer :user_id
      t.string :item_type
      t.integer :item_id
      t.integer :rating

      t.timestamps
    end
  end
end
