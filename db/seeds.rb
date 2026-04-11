teacher = Teacher.find_or_initialize_by(email: "teacher@snaptest.local")
teacher.name = "Учитель Demo"
teacher.password = "snaptest123"
teacher.password_confirmation = "snaptest123"
teacher.save!

school_class = teacher.school_classes.find_or_create_by!(name: "8А") do |klass|
  klass.description = "Демонстрационный класс"
end

%w[Аня Борис Вика Глеб Даша].each do |name|
  school_class.students.find_or_create_by!(name:)
end

assessment = teacher.assessments.find_or_create_by!(title: "Стартовый тест") do |test|
  test.description = "Пример теста для быстрой демонстрации проекта."
end

if assessment.questions.empty?
  assessment.questions.create!(
    body: "Какой язык программирования используется в этом проекте?",
    kind: "single_choice",
    position: 1,
    answer_options_attributes: [
      { content: "Ruby", correct: true, position: 1 },
      { content: "Python", correct: false, position: 2 },
      { content: "Java", correct: false, position: 3 }
    ]
  )

  assessment.questions.create!(
    body: "Как называется фреймворк, на котором построено приложение?",
    kind: "free_text",
    correct_text_answer: "Ruby on Rails",
    position: 2
  )
end
