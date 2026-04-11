class Assessment < ApplicationRecord
  belongs_to :teacher

  has_many :questions, -> { order(:position, :id) }, dependent: :destroy
  has_many :test_sessions, dependent: :restrict_with_error

  validates :title, presence: true

  def question_count
    questions.size
  end
end
