class SessionParticipant < ApplicationRecord
  belongs_to :test_session
  belongs_to :student, optional: true

  has_many :session_answers, dependent: :destroy

  before_validation :assign_anonymous_name, on: :create

  validates :display_name, presence: true, uniqueness: { scope: :test_session_id }
  validates :student_id, uniqueness: { scope: :test_session_id }, allow_nil: true

  scope :joined, -> { where.not(joined_at: nil) }

  private

  def assign_anonymous_name
    return if display_name.present?

    self.display_name = "Аноним #{test_session.session_participants.count + 1}"
  end
end
