require "test_helper"

class QuestionTest < ActiveSupport::TestCase
  test "normalizes free text answers" do
    assert_equal "ruby on rails", Question.normalize_text("  Ruby   on   Rails ")
  end

  test "requires exactly one correct option for single choice" do
    teacher = Teacher.create!(name: "T", email: "t1@example.com", password: "password", password_confirmation: "password")
    assessment = teacher.assessments.create!(title: "Quiz")
    question = assessment.questions.new(body: "2 + 2", kind: "single_choice", position: 1)
    question.answer_options.build(content: "3", correct: false, position: 1)
    question.answer_options.build(content: "4", correct: true, position: 2)

    assert_predicate question, :valid?
  end
end
