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

ActiveRecord::Schema[8.1].define(version: 2026_12_29_115526) do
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

  create_table "activities", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.text "content"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_activities_on_user_id"
  end

  create_table "balance_events", force: :cascade do |t|
    t.integer "change"
    t.text "action"
    t.bigint "user_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "status"
    t.index ["user_id"], name: "index_balance_events_on_user_id"
  end

  create_table "devlogs", force: :cascade do |t|
    t.string "title"
    t.text "description"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "project_id", null: false
    t.bigint "seconds"
    t.bigint "ship_id"
    t.index ["project_id"], name: "index_devlogs_on_project_id"
    t.index ["ship_id"], name: "index_devlogs_on_ship_id"
  end

  create_table "guide_progresses", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "guide_name", null: false
    t.integer "chapter_index", default: 0, null: false
    t.string "step_anchor"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id", "guide_name"], name: "index_guide_progresses_on_user_id_and_guide_name", unique: true
  end

  create_table "guides", force: :cascade do |t|
    t.string "name"
    t.text "description"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "hackatime_projects", force: :cascade do |t|
    t.bigint "seconds"
    t.string "name"
    t.bigint "user_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id", "name"], name: "index_hackatime_projects_on_user_id_and_name", unique: true
    t.index ["user_id"], name: "index_hackatime_projects_on_user_id"
  end

  create_table "project_hackatime_projects", force: :cascade do |t|
    t.bigint "project_id", null: false
    t.bigint "hackatime_project_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["hackatime_project_id"], name: "index_project_hackatime_projects_on_hackatime_project_id"
    t.index ["hackatime_project_id"], name: "index_project_hackatime_projects_on_hackatime_project_id_unique", unique: true
    t.index ["project_id"], name: "index_project_hackatime_projects_on_project_id"
  end

  create_table "projects", force: :cascade do |t|
    t.text "code_url"
    t.text "playable_url"
    t.text "description"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.string "name"
    t.text "ai_declaration"
    t.index ["user_id"], name: "index_projects_on_user_id"
  end

  create_table "ships", force: :cascade do |t|
    t.string "name"
    t.text "description"
    t.bigint "project_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "status"
    t.bigint "approved_seconds"
    t.index ["project_id"], name: "index_ships_on_project_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "hack_club_id", null: false
    t.string "email"
    t.string "name"
    t.string "first_name"
    t.string "last_name"
    t.string "slack_id"
    t.string "verification_status"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "token_expires_at"
    t.string "hackatime_token"
    t.integer "role"
    t.string "hackclub_auth_token"
    t.bigint "referred_by_id"
    t.string "referral_id", null: false
    t.index ["email"], name: "index_users_on_email"
    t.index ["hack_club_id"], name: "index_users_on_hack_club_id", unique: true
    t.index ["referral_id"], name: "index_users_on_referral_id", unique: true
    t.index ["referred_by_id"], name: "index_users_on_referred_by_id"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "activities", "users"
  add_foreign_key "balance_events", "users"
  add_foreign_key "devlogs", "projects"
  add_foreign_key "devlogs", "ships"
  add_foreign_key "guide_progresses", "users"
  add_foreign_key "hackatime_projects", "users"
  add_foreign_key "project_hackatime_projects", "hackatime_projects"
  add_foreign_key "project_hackatime_projects", "projects"
  add_foreign_key "projects", "users"
  add_foreign_key "ships", "projects"
  add_foreign_key "users", "users", column: "referred_by_id"
end
