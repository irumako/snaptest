class TestSession < ApplicationRecord
  include ActionView::RecordIdentifier
  include Turbo::Broadcastable

  STATUSES = %w[lobby in_progress finished].freeze
  PARTICIPANT_MODES = %w[class_select manual_name anonymous].freeze

  belongs_to :teacher
  belongs_to :assessment
  belongs_to :school_class, optional: true

  has_many :session_participants, dependent: :destroy
  has_many :session_answers, dependent: :destroy

  before_validation :ensure_join_token, on: :create

  validates :status, inclusion: { in: STATUSES }
  validates :participant_mode, inclusion: { in: PARTICIPANT_MODES }
  validates :join_token, presence: true, uniqueness: true
  validate :require_class_for_class_select

  scope :recent_first, -> { order(created_at: :desc) }

  def lobby?
    status == "lobby"
  end

  def in_progress?
    status == "in_progress"
  end

  def finished?
    status == "finished"
  end

  def current_question
    return unless in_progress?

    ordered_questions[current_question_position]
  end

  def ordered_questions
    @ordered_questions ||= assessment.questions.to_a
  end

  def current_question_deadline
    return if current_question.blank? || current_question.time_limit_seconds.blank? || current_question_started_at.blank?

    current_question_started_at + current_question.time_limit_seconds.seconds
  end

  def participants_count_label
    if school_class.present?
      "#{session_participants.count}/#{school_class.students.count}"
    else
      session_participants.count.to_s
    end
  end

  def start!
    update!(
      status: "in_progress",
      started_at: Time.current,
      current_question_position: 0,
      current_question_started_at: Time.current
    )
  end

  def advance!
    next_position = current_question_position + 1
    if next_position >= ordered_questions.size
      finish!
    else
      update!(current_question_position: next_position, current_question_started_at: Time.current)
    end
  end

  def finish!
    update!(status: "finished", finished_at: Time.current)
  end

  def score_for(participant)
    answers = session_answers.where(session_participant: participant)
    [answers.count(&:correct?), assessment.questions.count]
  end

  def named_mode?
    participant_mode != "anonymous"
  end

  def anonymous?
    participant_mode == "anonymous"
  end

  def participant_for(session_store)
    participant_id = session_store[session_key]
    session_participants.find_by(id: participant_id)
  end

  def remember_participant!(session_store, participant)
    session_store[session_key] = participant.id
  end

  private

  def require_class_for_class_select
    return unless participant_mode == "class_select" && school_class.blank?

    errors.add(:school_class, "нужно выбрать для режима выбора ученика из класса")
  end

  def ensure_join_token
    self.join_token ||= loop do
      token = SecureRandom.alphanumeric(8).downcase
      break token unless self.class.exists?(join_token: token)
    end
  end

  def session_key
    "participant_#{id}"
  end
end
