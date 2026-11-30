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

ActiveRecord::Schema[8.1].define(version: 2026_11_30_144331) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "chats", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "planting_id"
    t.string "title"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["planting_id"], name: "index_chats_on_planting_id"
    t.index ["user_id"], name: "index_chats_on_user_id"
  end

  create_table "crops", force: :cascade do |t|
    t.string "name"
    t.string "category"
    t.integer "sun_hours_min"
    t.integer "sow_from_month"
    t.integer "sow_to_month"
    t.integer "days_to_harvest"
    t.integer "min_temp_c"
    t.integer "max_temp_c"
    t.integer "yield_g_per_m2"
    t.integer "price_cents_per_kg"
    t.integer "co2_g_per_kg"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "guide_steps", force: :cascade do |t|
    t.bigint "task_id", null: false
    t.integer "position"
    t.string "title"
    t.string "body"
    t.string "callout_kind"
    t.string "callout_text"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["task_id"], name: "index_guide_steps_on_task_id"
  end

  create_table "harvests", force: :cascade do |t|
    t.bigint "planting_id", null: false
    t.date "harvested_on"
    t.integer "weight_g"
    t.string "note"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["planting_id"], name: "index_harvests_on_planting_id"
  end

  create_table "messages", force: :cascade do |t|
    t.bigint "chat_id", null: false
    t.string "role"
    t.string "content"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["chat_id"], name: "index_messages_on_chat_id"
  end

  create_table "plans", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "title"
    t.string "summary"
    t.date "starts_on"
    t.string "status"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_plans_on_user_id"
  end

  create_table "plantings", force: :cascade do |t|
    t.bigint "plan_id", null: false
    t.bigint "crop_id", null: false
    t.string "variety"
    t.string "container"
    t.integer "area_m2"
    t.date "planted_on"
    t.date "expected_harvest_on"
    t.string "stage"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["crop_id"], name: "index_plantings_on_crop_id"
    t.index ["plan_id"], name: "index_plantings_on_plan_id"
  end

  create_table "tasks", force: :cascade do |t|
    t.bigint "plan_id", null: false
    t.bigint "planting_id", null: false
    t.string "title"
    t.string "description"
    t.string "tools_required"
    t.string "kind"
    t.date "due_on"
    t.string "time_of_day"
    t.string "priority"
    t.integer "duration_min"
    t.string "status"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["plan_id"], name: "index_tasks_on_plan_id"
    t.index ["planting_id"], name: "index_tasks_on_planting_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "first_name"
    t.string "city"
    t.float "latitude"
    t.float "longitude"
    t.string "space_kind"
    t.integer "space_area_m2"
    t.integer "sun_hours_per_day"
    t.string "orientation"
    t.string "food_preferences"
    t.integer "weekly_minutes"
    t.string "care_style"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "chats", "plantings"
  add_foreign_key "chats", "users"
  add_foreign_key "guide_steps", "tasks"
  add_foreign_key "harvests", "plantings"
  add_foreign_key "messages", "chats"
  add_foreign_key "plans", "users"
  add_foreign_key "plantings", "crops"
  add_foreign_key "plantings", "plans"
  add_foreign_key "tasks", "plans"
  add_foreign_key "tasks", "plantings"
end
