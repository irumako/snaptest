class CreateTestSessions < ActiveRecord::Migration[8.1]
  def change
    create_table :test_sessions do |t|
      t.references :teacher, null: false, foreign_key: true
      t.references :assessment, null: false, foreign_key: true
      t.references :school_class, foreign_key: true
      t.string :status, null: false, default: "lobby"
      t.string :participant_mode, null: false, default: "manual_name"
      t.string :join_token, null: false
      t.integer :current_question_position, null: false, default: 0
      t.datetime :current_question_started_at
      t.datetime :started_at
      t.datetime :finished_at

      t.timestamps
    end

    add_index :test_sessions, :join_token, unique: true
  end
end
