class AnswerOption < ApplicationRecord
  belongs_to :question
  has_many :session_answers, dependent: :nullify

  validates :content, presence: true
  validates :position, presence: true
end
