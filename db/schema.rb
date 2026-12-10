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

ActiveRecord::Schema[8.1].define(version: 2026_12_10_100000) do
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

  create_table "crop_regions", force: :cascade do |t|
    t.bigint "crop_id", null: false
    t.bigint "region_id", null: false
    t.integer "sow_from_month"
    t.integer "sow_to_month"
    t.integer "days_to_harvest"
    t.text "local_tip"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["crop_id", "region_id"], name: "index_crop_regions_on_crop_id_and_region_id", unique: true
    t.index ["crop_id"], name: "index_crop_regions_on_crop_id"
    t.index ["region_id"], name: "index_crop_regions_on_region_id"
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
    t.integer "dry_days"
    t.string "status", default: "approved", null: false
    t.string "source", default: "catalog", null: false
    t.bigint "suggested_by_id"
    t.index ["suggested_by_id"], name: "index_crops_on_suggested_by_id"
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
    t.datetime "approved_at"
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
    t.string "health", default: "healthy", null: false
    t.string "learned_lessons", default: [], null: false, array: true
    t.boolean "stage_chosen", default: false, null: false
    t.index ["crop_id"], name: "index_plantings_on_crop_id"
    t.index ["plan_id"], name: "index_plantings_on_plan_id"
  end

  create_table "regions", force: :cascade do |t|
    t.string "code", null: false
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["code"], name: "index_regions_on_code", unique: true
  end

  create_table "solid_queue_batch_executions", force: :cascade do |t|
    t.bigint "job_id", null: false
    t.bigint "batch_id", null: false
    t.datetime "created_at", null: false
    t.index ["batch_id"], name: "index_solid_queue_batch_executions_on_batch_id"
    t.index ["job_id"], name: "index_solid_queue_batch_executions_on_job_id", unique: true
  end

  create_table "solid_queue_batches", force: :cascade do |t|
    t.string "active_job_batch_id"
    t.string "description"
    t.text "on_finish"
    t.text "on_success"
    t.text "on_failure"
    t.text "metadata"
    t.integer "total_jobs", default: 0, null: false
    t.integer "completed_jobs", default: 0, null: false
    t.integer "failed_jobs", default: 0, null: false
    t.datetime "enqueued_at"
    t.datetime "finished_at"
    t.datetime "failed_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["active_job_batch_id"], name: "index_solid_queue_batches_on_active_job_batch_id", unique: true
    t.index ["finished_at"], name: "index_solid_queue_batches_on_finished_at"
  end

  create_table "solid_queue_blocked_executions", force: :cascade do |t|
    t.bigint "job_id", null: false
    t.string "queue_name", null: false
    t.integer "priority", default: 0, null: false
    t.string "concurrency_key", null: false
    t.datetime "expires_at", null: false
    t.datetime "created_at", null: false
    t.index ["concurrency_key", "priority", "job_id"], name: "index_solid_queue_blocked_executions_for_release"
    t.index ["expires_at", "concurrency_key"], name: "index_solid_queue_blocked_executions_for_maintenance"
    t.index ["job_id"], name: "index_solid_queue_blocked_executions_on_job_id", unique: true
  end

  create_table "solid_queue_claimed_executions", force: :cascade do |t|
    t.bigint "job_id", null: false
    t.bigint "process_id"
    t.datetime "created_at", null: false
    t.index ["job_id"], name: "index_solid_queue_claimed_executions_on_job_id", unique: true
    t.index ["process_id", "job_id"], name: "index_solid_queue_claimed_executions_on_process_id_and_job_id"
  end

  create_table "solid_queue_failed_executions", force: :cascade do |t|
    t.bigint "job_id", null: false
    t.text "error"
    t.datetime "created_at", null: false
    t.index ["job_id"], name: "index_solid_queue_failed_executions_on_job_id", unique: true
  end

  create_table "solid_queue_jobs", force: :cascade do |t|
    t.string "queue_name", null: false
    t.string "class_name", null: false
    t.text "arguments"
    t.integer "priority", default: 0, null: false
    t.string "active_job_id"
    t.datetime "scheduled_at"
    t.datetime "finished_at"
    t.string "concurrency_key"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "batch_id"
    t.index ["active_job_id"], name: "index_solid_queue_jobs_on_active_job_id"
    t.index ["batch_id"], name: "index_solid_queue_jobs_on_batch_id"
    t.index ["class_name"], name: "index_solid_queue_jobs_on_class_name"
    t.index ["finished_at"], name: "index_solid_queue_jobs_on_finished_at"
    t.index ["queue_name", "finished_at"], name: "index_solid_queue_jobs_for_filtering"
    t.index ["scheduled_at", "finished_at"], name: "index_solid_queue_jobs_for_alerting"
  end

  create_table "solid_queue_pauses", force: :cascade do |t|
    t.string "queue_name", null: false
    t.datetime "created_at", null: false
    t.index ["queue_name"], name: "index_solid_queue_pauses_on_queue_name", unique: true
  end

  create_table "solid_queue_processes", force: :cascade do |t|
    t.string "kind", null: false
    t.datetime "last_heartbeat_at", null: false
    t.bigint "supervisor_id"
    t.integer "pid", null: false
    t.string "hostname"
    t.text "metadata"
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.index ["last_heartbeat_at"], name: "index_solid_queue_processes_on_last_heartbeat_at"
    t.index ["name", "supervisor_id"], name: "index_solid_queue_processes_on_name_and_supervisor_id", unique: true
    t.index ["supervisor_id"], name: "index_solid_queue_processes_on_supervisor_id"
  end

  create_table "solid_queue_ready_executions", force: :cascade do |t|
    t.bigint "job_id", null: false
    t.string "queue_name", null: false
    t.integer "priority", default: 0, null: false
    t.datetime "created_at", null: false
    t.index ["job_id"], name: "index_solid_queue_ready_executions_on_job_id", unique: true
    t.index ["priority", "job_id"], name: "index_solid_queue_poll_all"
    t.index ["queue_name", "priority", "job_id"], name: "index_solid_queue_poll_by_queue"
  end

  create_table "solid_queue_recurring_executions", force: :cascade do |t|
    t.bigint "job_id", null: false
    t.string "task_key", null: false
    t.datetime "run_at", null: false
    t.datetime "created_at", null: false
    t.index ["job_id"], name: "index_solid_queue_recurring_executions_on_job_id", unique: true
    t.index ["task_key", "run_at"], name: "index_solid_queue_recurring_executions_on_task_key_and_run_at", unique: true
  end

  create_table "solid_queue_recurring_tasks", force: :cascade do |t|
    t.string "key", null: false
    t.string "schedule", null: false
    t.string "command", limit: 2048
    t.string "class_name"
    t.text "arguments"
    t.string "queue_name"
    t.integer "priority", default: 0
    t.boolean "static", default: true, null: false
    t.text "description"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["key"], name: "index_solid_queue_recurring_tasks_on_key", unique: true
    t.index ["static"], name: "index_solid_queue_recurring_tasks_on_static"
  end

  create_table "solid_queue_scheduled_executions", force: :cascade do |t|
    t.bigint "job_id", null: false
    t.string "queue_name", null: false
    t.integer "priority", default: 0, null: false
    t.datetime "scheduled_at", null: false
    t.datetime "created_at", null: false
    t.index ["job_id"], name: "index_solid_queue_scheduled_executions_on_job_id", unique: true
    t.index ["scheduled_at", "priority", "job_id"], name: "index_solid_queue_dispatch_all"
  end

  create_table "solid_queue_semaphores", force: :cascade do |t|
    t.string "key", null: false
    t.integer "value", default: 1, null: false
    t.datetime "expires_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["expires_at"], name: "index_solid_queue_semaphores_on_expires_at"
    t.index ["key", "value"], name: "index_solid_queue_semaphores_on_key_and_value"
    t.index ["key"], name: "index_solid_queue_semaphores_on_key", unique: true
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
    t.string "soil_depth"
    t.boolean "covered"
    t.string "wind"
    t.string "water_access"
    t.string "growing_methods", default: [], null: false, array: true
    t.decimal "length_m", precision: 5, scale: 2
    t.decimal "width_m", precision: 5, scale: 2
    t.bigint "region_id"
    t.index ["region_id"], name: "index_spaces_on_region_id"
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
    t.date "away_from"
    t.date "away_until"
    t.boolean "admin", default: false, null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "chats", "plans"
  add_foreign_key "chats", "plantings"
  add_foreign_key "chats", "spaces"
  add_foreign_key "chats", "users"
  add_foreign_key "crop_regions", "crops"
  add_foreign_key "crop_regions", "regions"
  add_foreign_key "crops", "users", column: "suggested_by_id"
  add_foreign_key "guide_steps", "tasks"
  add_foreign_key "harvests", "plantings"
  add_foreign_key "messages", "chats"
  add_foreign_key "plans", "spaces"
  add_foreign_key "plantings", "crops"
  add_foreign_key "plantings", "plans"
  add_foreign_key "solid_queue_batch_executions", "solid_queue_batches", column: "batch_id", on_delete: :cascade
  add_foreign_key "solid_queue_batch_executions", "solid_queue_jobs", column: "job_id", on_delete: :cascade
  add_foreign_key "solid_queue_blocked_executions", "solid_queue_jobs", column: "job_id", on_delete: :cascade
  add_foreign_key "solid_queue_claimed_executions", "solid_queue_jobs", column: "job_id", on_delete: :cascade
  add_foreign_key "solid_queue_failed_executions", "solid_queue_jobs", column: "job_id", on_delete: :cascade
  add_foreign_key "solid_queue_ready_executions", "solid_queue_jobs", column: "job_id", on_delete: :cascade
  add_foreign_key "solid_queue_recurring_executions", "solid_queue_jobs", column: "job_id", on_delete: :cascade
  add_foreign_key "solid_queue_scheduled_executions", "solid_queue_jobs", column: "job_id", on_delete: :cascade
  add_foreign_key "spaces", "regions"
  add_foreign_key "spaces", "users"
  add_foreign_key "tasks", "plans"
  add_foreign_key "tasks", "plantings"
end
