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

ActiveRecord::Schema[8.1].define(version: 2026_11_29_212154) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "api_clients", force: :cascade do |t|
    t.string "name"
    t.string "token_digest"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["token_digest"], name: "index_api_clients_on_token_digest", unique: true
  end

  create_table "bookings", force: :cascade do |t|
    t.bigint "unit_id", null: false
    t.bigint "guest_id", null: false
    t.date "check_in", null: false
    t.date "check_out", null: false
    t.integer "guests_count"
    t.string "status", default: "pending", null: false
    t.integer "total_cents"
    t.string "reference"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["guest_id"], name: "index_bookings_on_guest_id"
    t.index ["reference"], name: "index_bookings_on_reference", unique: true
    t.index ["unit_id", "check_in", "check_out"], name: "index_bookings_on_unit_id_and_check_in_and_check_out"
    t.index ["unit_id"], name: "index_bookings_on_unit_id"
  end

  create_table "guests", force: :cascade do |t|
    t.string "first_name"
    t.string "last_name"
    t.string "email"
    t.string "phone"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_guests_on_email", unique: true
  end

  create_table "properties", force: :cascade do |t|
    t.string "name"
    t.string "city"
    t.string "country"
    t.text "description"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "units", force: :cascade do |t|
    t.bigint "property_id", null: false
    t.string "name"
    t.string "kind"
    t.integer "capacity"
    t.integer "nightly_rate_cents"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["property_id"], name: "index_units_on_property_id"
  end

  add_foreign_key "bookings", "guests"
  add_foreign_key "bookings", "units"
  add_foreign_key "units", "properties"
end
