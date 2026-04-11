class CreateSessionParticipantsAndAnswers < ActiveRecord::Migration[8.1]
  def change
    create_table :session_participants do |t|
      t.references :test_session, null: false, foreign_key: true
      t.references :student, foreign_key: true
      t.string :display_name, null: false
      t.boolean :anonymous, null: false, default: false
      t.datetime :joined_at

      t.timestamps
    end

    add_index :session_participants, %i[test_session_id display_name], unique: true
    add_index :session_participants, %i[test_session_id student_id], unique: true

    create_table :session_answers do |t|
      t.references :test_session, null: false, foreign_key: true
      t.references :session_participant, null: false, foreign_key: true
      t.references :question, null: false, foreign_key: true
      t.references :answer_option, foreign_key: true
      t.text :text_response
      t.boolean :correct, null: false, default: false

      t.timestamps
    end

    add_index :session_answers, %i[session_participant_id question_id], unique: true
  end
end
