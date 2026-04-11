class SchoolClass < ApplicationRecord
  belongs_to :teacher
  has_many :students, -> { order(:name) }, dependent: :destroy
  has_many :test_sessions, dependent: :nullify

  attr_accessor :student_names_text

  validates :name, presence: true

  after_initialize :set_default_student_names_text, if: :new_record?

  def normalized_student_names
    student_names_text.to_s.lines.map(&:strip).reject(&:blank?).uniq
  end

  def sync_student_names!
    names = normalized_student_names
    students.where.not(name: names).destroy_all

    existing = students.pluck(:name)
    (names - existing).each { |name| students.create!(name:) }
  end

  def student_names_value
    student_names_text.presence || students.map(&:name).join("\n")
  end

  private

  def set_default_student_names_text
    self.student_names_text ||= ""
  end
end
