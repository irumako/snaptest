class CreateAssessmentsAndQuestions < ActiveRecord::Migration[8.1]
  def change
    create_table :assessments do |t|
      t.references :teacher, null: false, foreign_key: true
      t.string :title, null: false
      t.text :description

      t.timestamps
    end

    create_table :questions do |t|
      t.references :assessment, null: false, foreign_key: true
      t.integer :position, null: false, default: 1
      t.string :kind, null: false, default: "single_choice"
      t.text :body, null: false
      t.text :image_urls
      t.string :video_url
      t.string :correct_text_answer
      t.integer :time_limit_seconds

      t.timestamps
    end

    create_table :answer_options do |t|
      t.references :question, null: false, foreign_key: true
      t.integer :position, null: false, default: 1
      t.string :content, null: false
      t.boolean :correct, null: false, default: false

      t.timestamps
    end
  end
end
