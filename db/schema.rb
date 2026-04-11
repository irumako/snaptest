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

ActiveRecord::Schema[8.1].define(version: 2026_04_11_130400) do
  create_table "answer_options", force: :cascade do |t|
    t.string "content", null: false
    t.boolean "correct", default: false, null: false
    t.datetime "created_at", null: false
    t.integer "position", default: 1, null: false
    t.integer "question_id", null: false
    t.datetime "updated_at", null: false
    t.index ["question_id"], name: "index_answer_options_on_question_id"
  end

  create_table "assessments", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "description"
    t.integer "teacher_id", null: false
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.index ["teacher_id"], name: "index_assessments_on_teacher_id"
  end

  create_table "questions", force: :cascade do |t|
    t.integer "assessment_id", null: false
    t.text "body", null: false
    t.string "correct_text_answer"
    t.datetime "created_at", null: false
    t.text "image_urls"
    t.string "kind", default: "single_choice", null: false
    t.integer "position", default: 1, null: false
    t.integer "time_limit_seconds"
    t.datetime "updated_at", null: false
    t.string "video_url"
    t.index ["assessment_id"], name: "index_questions_on_assessment_id"
  end

  create_table "school_classes", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "description"
    t.string "name", null: false
    t.integer "teacher_id", null: false
    t.datetime "updated_at", null: false
    t.index ["teacher_id"], name: "index_school_classes_on_teacher_id"
  end

  create_table "session_answers", force: :cascade do |t|
    t.integer "answer_option_id"
    t.boolean "correct", default: false, null: false
    t.datetime "created_at", null: false
    t.integer "question_id", null: false
    t.integer "session_participant_id", null: false
    t.integer "test_session_id", null: false
    t.text "text_response"
    t.datetime "updated_at", null: false
    t.index ["answer_option_id"], name: "index_session_answers_on_answer_option_id"
    t.index ["question_id"], name: "index_session_answers_on_question_id"
    t.index ["session_participant_id", "question_id"], name: "idx_on_session_participant_id_question_id_6853395fd5", unique: true
    t.index ["session_participant_id"], name: "index_session_answers_on_session_participant_id"
    t.index ["test_session_id"], name: "index_session_answers_on_test_session_id"
  end

  create_table "session_participants", force: :cascade do |t|
    t.boolean "anonymous", default: false, null: false
    t.datetime "created_at", null: false
    t.string "display_name", null: false
    t.datetime "joined_at"
    t.integer "student_id"
    t.integer "test_session_id", null: false
    t.datetime "updated_at", null: false
    t.index ["student_id"], name: "index_session_participants_on_student_id"
    t.index ["test_session_id", "display_name"], name: "index_session_participants_on_test_session_id_and_display_name", unique: true
    t.index ["test_session_id", "student_id"], name: "index_session_participants_on_test_session_id_and_student_id", unique: true
    t.index ["test_session_id"], name: "index_session_participants_on_test_session_id"
  end

  create_table "students", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.integer "school_class_id", null: false
    t.datetime "updated_at", null: false
    t.index ["school_class_id", "name"], name: "index_students_on_school_class_id_and_name", unique: true
    t.index ["school_class_id"], name: "index_students_on_school_class_id"
  end

  create_table "teachers", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email", null: false
    t.string "name", null: false
    t.string "password_digest", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_teachers_on_email", unique: true
  end

  create_table "test_sessions", force: :cascade do |t|
    t.integer "assessment_id", null: false
    t.datetime "created_at", null: false
    t.integer "current_question_position", default: 0, null: false
    t.datetime "current_question_started_at"
    t.datetime "finished_at"
    t.string "join_token", null: false
    t.string "participant_mode", default: "manual_name", null: false
    t.integer "school_class_id"
    t.datetime "started_at"
    t.string "status", default: "lobby", null: false
    t.integer "teacher_id", null: false
    t.datetime "updated_at", null: false
    t.index ["assessment_id"], name: "index_test_sessions_on_assessment_id"
    t.index ["join_token"], name: "index_test_sessions_on_join_token", unique: true
    t.index ["school_class_id"], name: "index_test_sessions_on_school_class_id"
    t.index ["teacher_id"], name: "index_test_sessions_on_teacher_id"
  end

  add_foreign_key "answer_options", "questions"
  add_foreign_key "assessments", "teachers"
  add_foreign_key "questions", "assessments"
  add_foreign_key "school_classes", "teachers"
  add_foreign_key "session_answers", "answer_options"
  add_foreign_key "session_answers", "questions"
  add_foreign_key "session_answers", "session_participants"
  add_foreign_key "session_answers", "test_sessions"
  add_foreign_key "session_participants", "students"
  add_foreign_key "session_participants", "test_sessions"
  add_foreign_key "students", "school_classes"
  add_foreign_key "test_sessions", "assessments"
  add_foreign_key "test_sessions", "school_classes"
  add_foreign_key "test_sessions", "teachers"
end
