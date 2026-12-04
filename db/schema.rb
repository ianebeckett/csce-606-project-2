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

ActiveRecord::Schema[8.1].define(version: 2026_12_01_000000) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "attempts", force: :cascade do |t|
    t.bigint "practice_session_id", null: false
    t.text "code", null: false
    t.string "language", default: "ruby", null: false
    t.string "judge_result", default: "Pending", null: false
    t.integer "passed_cases", default: 0, null: false
    t.integer "total_cases", default: 0, null: false
    t.text "error_message"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "judging_started_at"
    t.jsonb "compiler_diagnostics"
    t.index ["judge_result"], name: "index_attempts_on_judge_result"
    t.index ["practice_session_id"], name: "index_attempts_on_practice_session_id"
    t.check_constraint "language::text = ANY (ARRAY['ruby'::character varying, 'python'::character varying, 'go'::character varying, 'cpp'::character varying]::text[])", name: "attempts_supported_languages"
    t.check_constraint "passed_cases >= 0 AND total_cases >= passed_cases", name: "attempts_case_counts"
  end

  create_table "conversation_messages", force: :cascade do |t|
    t.bigint "practice_session_id", null: false
    t.bigint "attempt_id"
    t.string "role", null: false
    t.text "content", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "phase", default: "coaching", null: false
    t.index ["attempt_id"], name: "index_conversation_messages_on_attempt_id"
    t.index ["practice_session_id"], name: "index_conversation_messages_on_practice_session_id"
  end

  create_table "delayed_jobs", force: :cascade do |t|
    t.integer "priority", default: 0, null: false
    t.integer "attempts", default: 0, null: false
    t.text "handler", null: false
    t.text "last_error"
    t.datetime "run_at"
    t.datetime "locked_at"
    t.datetime "failed_at"
    t.string "locked_by"
    t.string "queue"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.index ["priority", "run_at"], name: "delayed_jobs_priority"
  end

  create_table "practice_sessions", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "problem_id", null: false
    t.string "status", default: "in_progress", null: false
    t.integer "review_rating"
    t.text "feedback_summary"
    t.datetime "started_at", null: false
    t.datetime "completed_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.date "practice_date", null: false
    t.string "coaching_state", default: "problem", null: false
    t.string "coach_persona", default: "senior_swe", null: false
    t.datetime "review_scheduled_at"
    t.integer "review_base_interval_days"
    t.string "interview_state", default: "not_started", null: false
    t.index ["problem_id"], name: "index_practice_sessions_on_problem_id"
    t.index ["user_id", "problem_id", "practice_date"], name: "index_practice_sessions_on_user_problem_date", unique: true
    t.index ["user_id"], name: "index_practice_sessions_on_user_id"
  end

  create_table "problems", force: :cascade do |t|
    t.bigint "topic_id", null: false
    t.string "slug", null: false
    t.string "title", null: false
    t.text "description", null: false
    t.string "difficulty", default: "Easy", null: false
    t.string "source_url", null: false
    t.string "method_name", null: false
    t.string "input_kind", default: "arguments", null: false
    t.string "comparison", default: "exact", null: false
    t.text "starter_code", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.text "interview_prompt"
    t.json "interview_details"
    t.text "interview_twist"
    t.index ["slug"], name: "index_problems_on_slug", unique: true
    t.index ["topic_id"], name: "index_problems_on_topic_id"
  end

  create_table "review_schedules", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "problem_id", null: false
    t.date "next_review_date", null: false
    t.integer "interval_days", default: 1, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.date "scheduled_for"
    t.datetime "reviewed_at"
    t.index ["problem_id"], name: "index_review_schedules_on_problem_id"
    t.index ["user_id", "problem_id"], name: "index_review_schedules_on_user_id_and_problem_id", unique: true
    t.index ["user_id"], name: "index_review_schedules_on_user_id"
    t.check_constraint "interval_days >= 1", name: "review_schedules_positive_interval"
  end

  create_table "test_cases", force: :cascade do |t|
    t.bigint "problem_id", null: false
    t.json "input", null: false
    t.json "expected_output", null: false
    t.integer "position", null: false
    t.boolean "visible", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["problem_id", "position"], name: "index_test_cases_on_problem_id_and_position", unique: true
    t.index ["problem_id"], name: "index_test_cases_on_problem_id"
  end

  create_table "topic_prerequisites", force: :cascade do |t|
    t.bigint "topic_id", null: false
    t.bigint "prerequisite_topic_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["prerequisite_topic_id"], name: "index_topic_prerequisites_on_prerequisite_topic_id"
    t.index ["topic_id", "prerequisite_topic_id"], name: "idx_on_topic_id_prerequisite_topic_id_1515a7b7d6", unique: true
    t.index ["topic_id"], name: "index_topic_prerequisites_on_topic_id"
    t.check_constraint "topic_id <> prerequisite_topic_id", name: "topics_cannot_require_themselves"
  end

  create_table "topics", force: :cascade do |t|
    t.string "name", null: false
    t.integer "position", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_topics_on_name", unique: true
  end

  create_table "users", force: :cascade do |t|
    t.string "email", null: false
    t.string "password_digest", null: false
    t.string "role", default: "Free", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "all_problems_unlocked", default: false, null: false
    t.string "coach_persona", default: "senior_swe", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
  end

  add_foreign_key "attempts", "practice_sessions"
  add_foreign_key "conversation_messages", "attempts"
  add_foreign_key "conversation_messages", "practice_sessions"
  add_foreign_key "practice_sessions", "problems"
  add_foreign_key "practice_sessions", "users"
  add_foreign_key "problems", "topics"
  add_foreign_key "review_schedules", "problems"
  add_foreign_key "review_schedules", "users"
  add_foreign_key "test_cases", "problems"
  add_foreign_key "topic_prerequisites", "topics"
  add_foreign_key "topic_prerequisites", "topics", column: "prerequisite_topic_id"
end
