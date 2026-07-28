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

ActiveRecord::Schema[8.1].define(version: 2026_07_22_201004) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"
  enable_extension "pgcrypto"

  # Custom types defined in this database.
  # Note that some types may not work with other database engines. Be careful if changing database.
  create_enum "claim_stance", ["pro", "con"]

  create_table "active_storage_attachments", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "blob_id", null: false
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.uuid "record_id", null: false
    t.string "record_type", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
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

  create_table "active_storage_variant_records", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "categories", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "description"
    t.string "name", null: false
    t.string "slug", null: false
    t.datetime "updated_at", null: false
    t.index ["slug"], name: "index_categories_on_slug", unique: true
  end

  create_table "claims", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.text "body", default: "", null: false
    t.datetime "created_at", null: false
    t.uuid "debate_id", null: false
    t.enum "stance", enum_type: "claim_stance"
    t.string "title", default: "", null: false
    t.datetime "updated_at", null: false
    t.uuid "user_id", null: false
    t.index ["debate_id"], name: "index_claims_on_debate_id"
    t.index ["user_id"], name: "index_claims_on_user_id"
  end

  create_table "debate_participants", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.uuid "debate_id", null: false
    t.datetime "updated_at", null: false
    t.uuid "user_id", null: false
    t.index ["debate_id", "user_id"], name: "index_debate_participants_on_debate_id_and_user_id", unique: true
    t.index ["debate_id"], name: "index_debate_participants_on_debate_id"
    t.index ["user_id"], name: "index_debate_participants_on_user_id"
  end

  create_table "debate_transitions", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "actor_id"
    t.string "badge_label"
    t.datetime "created_at", null: false
    t.uuid "debate_id", null: false
    t.string "event_type", null: false
    t.jsonb "metadata", default: {}
    t.text "preview"
    t.string "subtitle"
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.index ["actor_id"], name: "index_debate_transitions_on_actor_id"
    t.index ["created_at"], name: "index_debate_transitions_on_created_at"
    t.index ["debate_id", "created_at"], name: "index_debate_transitions_on_debate_id_and_created_at"
    t.index ["debate_id"], name: "index_debate_transitions_on_debate_id"
    t.index ["event_type"], name: "index_debate_transitions_on_event_type"
  end

  create_table "debates", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "category_id", null: false
    t.datetime "created_at", null: false
    t.uuid "created_by_id", null: false
    t.text "description", null: false
    t.integer "discussion_duration", default: 48, null: false
    t.string "phase", default: "upcoming", null: false
    t.string "slug"
    t.datetime "starts_at", null: false
    t.string "tags", default: [], array: true
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.text "verdict"
    t.integer "voting_duration", default: 72, null: false
    t.index ["category_id"], name: "index_debates_on_category_id"
    t.index ["created_by_id"], name: "index_debates_on_created_by_id"
    t.index ["phase"], name: "index_debates_on_phase"
    t.index ["slug"], name: "index_debates_on_slug", unique: true
    t.index ["starts_at"], name: "index_debates_on_starts_at"
    t.index ["tags"], name: "index_debates_on_tags", using: :gin
  end

  create_table "discussion_votes", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "claim_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.uuid "user_id", null: false
    t.integer "vote_value", null: false
    t.index ["claim_id"], name: "index_discussion_votes_on_claim_id"
    t.index ["user_id", "claim_id"], name: "index_discussion_votes_on_user_id_and_claim_id", unique: true
    t.index ["user_id"], name: "index_discussion_votes_on_user_id"
  end

  create_table "final_votes", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "claim_id", null: false
    t.datetime "created_at", null: false
    t.integer "score", default: 0, null: false
    t.datetime "updated_at", null: false
    t.uuid "user_id", null: false
    t.index ["claim_id"], name: "index_final_votes_on_claim_id"
    t.index ["user_id", "claim_id"], name: "index_final_votes_on_user_id_and_claim_id", unique: true
    t.index ["user_id"], name: "index_final_votes_on_user_id"
  end

  create_table "friendly_id_slugs", force: :cascade do |t|
    t.datetime "created_at"
    t.string "scope"
    t.string "slug", null: false
    t.integer "sluggable_id", null: false
    t.string "sluggable_type", limit: 50
    t.index ["slug", "sluggable_type", "scope"], name: "index_friendly_id_slugs_on_slug_and_sluggable_type_and_scope", unique: true
    t.index ["slug", "sluggable_type"], name: "index_friendly_id_slugs_on_slug_and_sluggable_type"
    t.index ["sluggable_type", "sluggable_id"], name: "index_friendly_id_slugs_on_sluggable_type_and_sluggable_id"
  end

  create_table "moderation_reports", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "action_taken"
    t.float "ai_confidence_action"
    t.float "ai_confidence_score"
    t.string "ai_detected_reason"
    t.string "ai_suggested_action"
    t.datetime "created_at", null: false
    t.text "details"
    t.uuid "moderator_id"
    t.boolean "notified_reported_user", default: false
    t.boolean "notified_reporter", default: false
    t.string "reason", null: false
    t.uuid "reportable_id", null: false
    t.string "reportable_type", null: false
    t.uuid "reported_user_id", null: false
    t.uuid "reporter_id", null: false
    t.text "resolution_notes"
    t.datetime "resolved_at"
    t.string "status", default: "pending", null: false
    t.datetime "updated_at", null: false
    t.index ["created_at"], name: "index_moderation_reports_on_created_at"
    t.index ["moderator_id"], name: "index_moderation_reports_on_moderator_id"
    t.index ["reportable_type", "reportable_id"], name: "idx_moderation_reports_on_reportable"
    t.index ["reported_user_id"], name: "index_moderation_reports_on_reported_user_id"
    t.index ["reporter_id"], name: "index_moderation_reports_on_reporter_id"
    t.index ["status"], name: "index_moderation_reports_on_status"
  end

  create_table "notifications", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "category", null: false
    t.datetime "created_at", null: false
    t.text "message", null: false
    t.jsonb "metadata", default: {}
    t.uuid "notifiable_id"
    t.string "notifiable_type"
    t.integer "priority", default: 0
    t.datetime "read_at"
    t.uuid "triggered_by_id"
    t.datetime "updated_at", null: false
    t.uuid "user_id", null: false
    t.index ["created_at"], name: "index_notifications_on_created_at"
    t.index ["notifiable_id", "notifiable_type"], name: "index_notifications_on_notifiable_id_and_notifiable_type"
    t.index ["user_id", "category"], name: "index_notifications_on_user_id_and_category"
    t.index ["user_id", "notifiable_id", "notifiable_type"], name: "idx_notifications_on_user_and_notifiable"
    t.index ["user_id", "read_at"], name: "index_notifications_on_user_id_and_read_at"
    t.index ["user_id"], name: "index_notifications_on_user_id"
  end

  create_table "replies", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.text "body", null: false
    t.uuid "claim_id", null: false
    t.datetime "created_at", null: false
    t.uuid "parent_id"
    t.string "stance"
    t.datetime "updated_at", null: false
    t.uuid "user_id", null: false
    t.integer "vote_value", default: 0
    t.index ["claim_id", "created_at"], name: "index_replies_on_claim_id_and_created_at"
    t.index ["claim_id"], name: "index_replies_on_claim_id"
    t.index ["parent_id"], name: "index_replies_on_parent_id"
    t.index ["user_id"], name: "index_replies_on_user_id"
  end

  create_table "user_achievements", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "category", null: false
    t.datetime "created_at", null: false
    t.text "description"
    t.jsonb "metadata", default: {}
    t.string "name", null: false
    t.datetime "unlocked_at", null: false
    t.datetime "updated_at", null: false
    t.uuid "user_id", null: false
    t.index ["user_id", "category"], name: "index_user_achievements_on_user_id_and_category"
    t.index ["user_id"], name: "index_user_achievements_on_user_id"
  end

  create_table "user_activities", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "activity_type", null: false
    t.datetime "created_at", null: false
    t.jsonb "metadata", default: {}
    t.text "preview"
    t.uuid "source_id"
    t.string "source_type"
    t.string "subtitle"
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.uuid "user_id", null: false
    t.index ["activity_type"], name: "index_user_activities_on_activity_type"
    t.index ["created_at"], name: "index_user_activities_on_created_at"
    t.index ["source_id", "source_type"], name: "index_user_activities_on_source_id_and_source_type"
    t.index ["user_id", "created_at"], name: "index_user_activities_on_user_id_and_created_at"
    t.index ["user_id"], name: "index_user_activities_on_user_id"
  end

  create_table "user_stats", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.integer "accepted_rebuttals", default: 0
    t.float "avg_rating", default: 0.0
    t.jsonb "awards", default: {}
    t.integer "claims_count", default: 0
    t.integer "community_favorites", default: 0
    t.datetime "created_at", null: false
    t.integer "debates_count", default: 0
    t.integer "debates_participated", default: 0
    t.jsonb "frequently_debated_topics", default: {}
    t.datetime "last_calculated_at"
    t.integer "moderator_highlights", default: 0
    t.string "preferred_stance"
    t.integer "rank", default: 0
    t.integer "reputation", default: 0
    t.string "strongest_category"
    t.datetime "updated_at", null: false
    t.uuid "user_id", null: false
    t.integer "wins_count", default: 0
    t.index ["reputation"], name: "index_user_stats_on_reputation"
    t.index ["user_id"], name: "index_user_stats_on_user_id", unique: true
  end

  create_table "users", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.boolean "active", default: true, null: false
    t.boolean "admin", default: false, null: false
    t.boolean "banned", default: false
    t.text "biography"
    t.text "contribution_philosophy"
    t.datetime "created_at", null: false
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "first_name", default: "", null: false
    t.text "interests", default: [], null: false, array: true
    t.string "last_name"
    t.jsonb "notification_preferences", default: {}
    t.integer "previous_reports_count", default: 0
    t.datetime "remember_created_at"
    t.datetime "reset_password_sent_at"
    t.string "reset_password_token"
    t.datetime "suspended_until"
    t.boolean "system_user", default: false
    t.text "tags", default: [], null: false, array: true
    t.datetime "updated_at", null: false
    t.string "username", default: "", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
    t.index ["system_user"], name: "index_users_on_system_user"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "claims", "debates"
  add_foreign_key "claims", "users"
  add_foreign_key "debate_participants", "debates"
  add_foreign_key "debate_participants", "users"
  add_foreign_key "debate_transitions", "debates"
  add_foreign_key "debate_transitions", "users", column: "actor_id"
  add_foreign_key "debates", "categories"
  add_foreign_key "debates", "users", column: "created_by_id"
  add_foreign_key "discussion_votes", "claims"
  add_foreign_key "discussion_votes", "users"
  add_foreign_key "final_votes", "claims"
  add_foreign_key "final_votes", "users"
  add_foreign_key "moderation_reports", "users", column: "moderator_id"
  add_foreign_key "moderation_reports", "users", column: "reported_user_id"
  add_foreign_key "moderation_reports", "users", column: "reporter_id"
  add_foreign_key "notifications", "users"
  add_foreign_key "notifications", "users", column: "triggered_by_id"
  add_foreign_key "replies", "claims"
  add_foreign_key "replies", "replies", column: "parent_id"
  add_foreign_key "replies", "users"
  add_foreign_key "user_achievements", "users"
  add_foreign_key "user_activities", "users"
  add_foreign_key "user_stats", "users"
end
