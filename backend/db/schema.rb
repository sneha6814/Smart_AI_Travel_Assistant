# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.0].define(version: 2025_11_26_214856) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "attractions", force: :cascade do |t|
    t.bigint "destination_id", null: false
    t.string "name"
    t.string "category"
    t.text "description"
    t.integer "ticket_price"
    t.string "opening_hours"
    t.float "latitude"
    t.float "longitude"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "popularity_score", default: 50
    t.integer "duration_minutes"
    t.string "best_time"
    t.index ["destination_id"], name: "index_attractions_on_destination_id"
  end

  create_table "destinations", force: :cascade do |t|
    t.string "name"
    t.string "country"
    t.text "description"
    t.integer "average_budget"
    t.string "best_season"
    t.float "latitude"
    t.float "longitude"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "popularity_score", default: 50
  end

  create_table "hotels", force: :cascade do |t|
    t.bigint "destination_id", null: false
    t.string "name"
    t.string "address"
    t.float "rating"
    t.integer "price_per_night"
    t.text "amenities"
    t.float "latitude"
    t.float "longitude"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "check_in_time"
    t.string "check_out_time"
    t.index ["destination_id"], name: "index_hotels_on_destination_id"
  end

  create_table "itineraries", force: :cascade do |t|
    t.integer "user_id"
    t.bigint "destination_id", null: false
    t.date "start_date"
    t.date "end_date"
    t.integer "total_budget"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.jsonb "details"
    t.index ["destination_id"], name: "index_itineraries_on_destination_id"
  end

  create_table "itinerary_items", force: :cascade do |t|
    t.bigint "itinerary_id", null: false
    t.string "item_type"
    t.integer "item_id"
    t.integer "day_number"
    t.string "time"
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "meal_type"
    t.integer "travel_time_minutes"
    t.index ["itinerary_id"], name: "index_itinerary_items_on_itinerary_id"
  end

  create_table "restaurants", force: :cascade do |t|
    t.bigint "destination_id", null: false
    t.string "name"
    t.string "address"
    t.string "cuisine_type"
    t.integer "average_cost"
    t.float "rating"
    t.float "latitude"
    t.float "longitude"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "opening_hours"
    t.index ["destination_id"], name: "index_restaurants_on_destination_id"
  end

  create_table "user_interactions", force: :cascade do |t|
    t.integer "user_id"
    t.string "item_type"
    t.integer "item_id"
    t.integer "rating"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "users", force: :cascade do |t|
    t.string "name"
    t.string "email"
    t.string "password_digest"
    t.string "role"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  add_foreign_key "attractions", "destinations"
  add_foreign_key "hotels", "destinations"
  add_foreign_key "itineraries", "destinations"
  add_foreign_key "itinerary_items", "itineraries"
  add_foreign_key "restaurants", "destinations"
end
