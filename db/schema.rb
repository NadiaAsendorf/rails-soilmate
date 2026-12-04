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

ActiveRecord::Schema[8.1].define(version: 2026_12_04_092330) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "active_storage_attachments", force: :cascade do |t|
    t.string "name", null: false
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.string "key", null: false
    t.string "filename", null: false
    t.string "content_type"
    t.text "metadata"
    t.string "service_name", null: false
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.datetime "created_at", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "chats", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "planting_id"
    t.string "title", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "kind", default: "question", null: false
    t.bigint "space_id"
    t.bigint "plan_id"
    t.index ["plan_id"], name: "index_chats_on_plan_id"
    t.index ["planting_id"], name: "index_chats_on_planting_id"
    t.index ["space_id"], name: "index_chats_on_space_id"
    t.index ["user_id"], name: "index_chats_on_user_id"
  end

  create_table "crops", force: :cascade do |t|
    t.string "name"
    t.string "category"
    t.decimal "sun_hours_min", precision: 3, scale: 1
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
    t.integer "plastic_g_per_kg"
    t.text "watch_out"
    t.text "ready_sign"
    t.text "care_tip"
    t.text "story"
    t.integer "min_depth_cm"
    t.integer "spacing_cm"
    t.string "start_with"
    t.integer "seeds_per_packet"
    t.boolean "perennial", default: false, null: false
    t.boolean "garden_only", default: false, null: false
    t.decimal "max_area_m2", precision: 4, scale: 2
    t.string "origin"
    t.text "how_to_sow"
    t.text "watering"
    t.text "companions"
    t.text "in_the_kitchen"
    t.text "problems"
    t.text "preserving"
  end

  create_table "guide_steps", force: :cascade do |t|
    t.bigint "task_id", null: false
    t.integer "position"
    t.string "title"
    t.text "body"
    t.string "callout_kind"
    t.text "callout_text"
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
    t.string "role", null: false
    t.text "content", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.jsonb "proposal"
    t.index ["chat_id"], name: "index_messages_on_chat_id"
  end

  create_table "plans", force: :cascade do |t|
    t.string "title"
    t.text "summary"
    t.date "starts_on"
    t.string "status", default: "active"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "space_id", null: false
    t.integer "estimated_harvest_g"
    t.integer "estimated_co2_saved_g"
    t.integer "estimated_money_saved_cents"
    t.integer "estimated_plastic_saved_g"
    t.integer "estimated_veg_share_percent"
    t.index ["space_id"], name: "index_plans_on_space_id"
    t.index ["space_id"], name: "index_plans_one_active_per_space", unique: true, where: "((status)::text = 'active'::text)"
  end

  create_table "plantings", force: :cascade do |t|
    t.bigint "plan_id", null: false
    t.bigint "crop_id", null: false
    t.string "variety"
    t.string "container"
    t.decimal "area_m2", precision: 6, scale: 2
    t.date "planted_on"
    t.date "expected_harvest_on"
    t.string "stage"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["crop_id"], name: "index_plantings_on_crop_id"
    t.index ["plan_id"], name: "index_plantings_on_plan_id"
  end

  create_table "spaces", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "name"
    t.string "kind"
    t.decimal "area_m2", precision: 6, scale: 2
    t.decimal "sun_hours_per_day", precision: 3, scale: 1
    t.string "orientation"
    t.string "city"
    t.float "latitude"
    t.float "longitude"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "growing_method"
    t.string "soil_depth"
    t.boolean "covered"
    t.string "wind"
    t.string "water_access"
    t.index ["user_id"], name: "index_spaces_on_user_id"
  end

  create_table "tasks", force: :cascade do |t|
    t.bigint "plan_id", null: false
    t.bigint "planting_id"
    t.string "title"
    t.text "description"
    t.string "tools_required"
    t.string "kind", default: "care"
    t.date "due_on"
    t.string "time_of_day"
    t.string "priority", default: "normal"
    t.integer "duration_min"
    t.string "status", default: "pending"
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
    t.text "food_preferences"
    t.integer "weekly_minutes"
    t.string "care_style"
    t.integer "household_adults"
    t.integer "household_kids"
    t.datetime "notifications_seen_at"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "chats", "plans"
  add_foreign_key "chats", "plantings"
  add_foreign_key "chats", "spaces"
  add_foreign_key "chats", "users"
  add_foreign_key "guide_steps", "tasks"
  add_foreign_key "harvests", "plantings"
  add_foreign_key "messages", "chats"
  add_foreign_key "plans", "spaces"
  add_foreign_key "plantings", "crops"
  add_foreign_key "plantings", "plans"
  add_foreign_key "spaces", "users"
  add_foreign_key "tasks", "plans"
  add_foreign_key "tasks", "plantings"
end
