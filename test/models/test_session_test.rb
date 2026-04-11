require "test_helper"

class TestSessionTest < ActiveSupport::TestCase
  test "class_select requires a class" do
    teacher = Teacher.create!(name: "T", email: "t2@example.com", password: "password", password_confirmation: "password")
    assessment = teacher.assessments.create!(title: "Quiz")
    test_session = teacher.test_sessions.new(assessment:, participant_mode: "class_select")

    assert_not test_session.valid?
  end

  test "generates join token" do
    teacher = Teacher.create!(name: "T", email: "t3@example.com", password: "password", password_confirmation: "password")
    assessment = teacher.assessments.create!(title: "Quiz")
    test_session = teacher.test_sessions.create!(assessment:, participant_mode: "manual_name")

    assert_predicate test_session.join_token, :present?
  end
end
