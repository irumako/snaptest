class SessionAnswer < ApplicationRecord
  belongs_to :test_session
  belongs_to :session_participant
  belongs_to :question
  belongs_to :answer_option, optional: true

  scope :correct, -> { where(correct: true) }

  validates :question_id, uniqueness: { scope: :session_participant_id }

  before_validation :sync_test_session
  before_validation :normalize_text_response
  before_save :compute_correctness

  def answered?
    answer_option_id.present? || text_response.present?
  end

  private

  def sync_test_session
    self.test_session ||= session_participant&.test_session
  end

  def normalize_text_response
    self.text_response = text_response.to_s.strip.presence
  end

  def compute_correctness
    self.correct = question.correct_for?(self)
  end
end
