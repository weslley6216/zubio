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

ActiveRecord::Schema[8.1].define(version: 2027_01_02_041621) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "btree_gist"
  enable_extension "citext"
  enable_extension "pg_catalog.plpgsql"

  create_table "active_storage_attachments", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.bigint "record_id", null: false
    t.string "record_type", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.string "content_type"
    t.datetime "created_at", null: false
    t.string "filename", null: false
    t.string "key", null: false
    t.text "metadata"
    t.string "service_name", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "appointments", force: :cascade do |t|
    t.string "cancel_token", null: false
    t.bigint "client_id", null: false
    t.datetime "created_at", null: false
    t.datetime "ends_at", null: false
    t.bigint "professional_id", null: false
    t.bigint "service_id", null: false
    t.datetime "starts_at", null: false
    t.string "status", default: "confirmed", null: false
    t.bigint "tenant_id", null: false
    t.datetime "updated_at", null: false
    t.datetime "claimed_at"
    t.index ["cancel_token"], name: "index_appointments_on_cancel_token", unique: true
    t.index ["professional_id"], name: "index_appointments_on_professional_id"
    t.index ["service_id"], name: "index_appointments_on_service_id"
    t.index ["tenant_id", "professional_id", "starts_at"], name: "idx_on_tenant_id_professional_id_starts_at_4775c6f93a"
    t.index ["tenant_id"], name: "index_appointments_on_tenant_id"
    t.check_constraint "ends_at > starts_at", name: "appointments_positive_duration"
    t.exclusion_constraint "professional_id WITH =, tsrange(starts_at, ends_at, '[)'::text) WITH &&", where: "(status)::text <> 'cancelled'::text", using: :gist, name: "appointments_no_overlap"
  end

  create_table "brandings", force: :cascade do |t|
    t.string "accent_hex", null: false
    t.datetime "created_at", null: false
    t.bigint "tenant_id", null: false
    t.datetime "updated_at", null: false
    t.string "background_hex"
    t.string "panel_color"
    t.jsonb "logo_frame", default: {}, null: false
    t.index ["tenant_id"], name: "index_brandings_on_tenant_id", unique: true
  end

  create_table "clients", force: :cascade do |t|
    t.datetime "account_linked_at"
    t.datetime "created_at", null: false
    t.string "email"
    t.string "google_uid"
    t.integer "handoff_generation", default: 0, null: false
    t.string "name", null: false
    t.string "phone", null: false
    t.bigint "tenant_id", null: false
    t.datetime "updated_at", null: false
    t.datetime "app_installed_at"
    t.index ["tenant_id", "google_uid"], name: "index_clients_on_tenant_id_and_google_uid", unique: true, where: "(google_uid IS NOT NULL)"
    t.index ["tenant_id", "phone"], name: "index_clients_on_tenant_id_and_phone", unique: true
  end

  create_table "professionals", force: :cascade do |t|
    t.boolean "active", default: true, null: false
    t.text "bio"
    t.datetime "created_at", null: false
    t.string "display_name", null: false
    t.bigint "tenant_id", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id"
    t.index ["tenant_id"], name: "index_professionals_on_tenant_id"
    t.index ["user_id"], name: "index_professionals_on_user_id", unique: true
  end

  create_table "schedule_exceptions", force: :cascade do |t|
    t.boolean "closed", default: true, null: false
    t.time "closes_at"
    t.datetime "created_at", null: false
    t.date "occurs_on", null: false
    t.time "opens_at"
    t.bigint "professional_id", null: false
    t.string "reason"
    t.bigint "tenant_id", null: false
    t.datetime "updated_at", null: false
    t.index ["professional_id"], name: "index_schedule_exceptions_on_professional_id"
    t.index ["tenant_id", "professional_id", "occurs_on"], name: "idx_on_tenant_id_professional_id_occurs_on_e12d84bfc2", unique: true
    t.index ["tenant_id"], name: "index_schedule_exceptions_on_tenant_id"
  end

  create_table "services", force: :cascade do |t|
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.text "description"
    t.integer "duration_minutes", null: false
    t.citext "name", null: false
    t.integer "price_cents"
    t.boolean "show_price", default: true, null: false
    t.bigint "tenant_id", null: false
    t.datetime "updated_at", null: false
    t.index ["tenant_id", "name"], name: "index_services_on_tenant_id_and_name", unique: true
    t.index ["tenant_id"], name: "index_services_on_tenant_id"
  end

  create_table "sessions", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "tenant_id", null: false
    t.string "ip_address"
    t.string "user_agent"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["tenant_id"], name: "index_sessions_on_tenant_id"
    t.index ["user_id"], name: "index_sessions_on_user_id"
  end

  create_table "tenants", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.citext "custom_domain"
    t.datetime "custom_domain_verified_at"
    t.string "name"
    t.datetime "onboarding_completed_at"
    t.string "status", default: "active", null: false
    t.citext "subdomain", null: false
    t.datetime "updated_at", null: false
    t.index ["custom_domain"], name: "index_tenants_on_custom_domain", unique: true
    t.index ["subdomain"], name: "index_tenants_on_subdomain", unique: true
  end

  create_table "users", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.citext "email", null: false
    t.integer "handoff_generation", default: 0, null: false
    t.string "name", null: false
    t.string "password_digest"
    t.integer "password_reset_generation", default: 0, null: false
    t.string "role"
    t.bigint "tenant_id", null: false
    t.datetime "updated_at", null: false
    t.index ["tenant_id", "email"], name: "index_users_on_tenant_id_and_email", unique: true
    t.index ["tenant_id"], name: "index_users_on_tenant_id"
  end

  create_table "working_hours", force: :cascade do |t|
    t.time "closes_at", null: false
    t.datetime "created_at", null: false
    t.time "opens_at", null: false
    t.bigint "professional_id", null: false
    t.bigint "tenant_id", null: false
    t.datetime "updated_at", null: false
    t.integer "weekday", limit: 2, null: false
    t.index ["professional_id"], name: "index_working_hours_on_professional_id"
    t.index ["tenant_id", "professional_id", "weekday"], name: "idx_on_tenant_id_professional_id_weekday_d9e149b6a6"
    t.index ["tenant_id"], name: "index_working_hours_on_tenant_id"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "appointments", "clients"
  add_foreign_key "appointments", "professionals"
  add_foreign_key "appointments", "services"
  add_foreign_key "appointments", "tenants"
  add_foreign_key "brandings", "tenants"
  add_foreign_key "clients", "tenants"
  add_foreign_key "professionals", "tenants"
  add_foreign_key "professionals", "users"
  add_foreign_key "schedule_exceptions", "professionals"
  add_foreign_key "schedule_exceptions", "tenants"
  add_foreign_key "services", "tenants"
  add_foreign_key "sessions", "tenants"
  add_foreign_key "sessions", "users"
  add_foreign_key "users", "tenants"
  add_foreign_key "working_hours", "professionals"
  add_foreign_key "working_hours", "tenants"
end
