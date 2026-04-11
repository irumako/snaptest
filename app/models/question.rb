class Question < ApplicationRecord
  KINDS = %w[single_choice free_text].freeze

  belongs_to :assessment
  has_many :answer_options, -> { order(:position, :id) }, dependent: :destroy
  has_many :session_answers, dependent: :destroy
  accepts_nested_attributes_for :answer_options, allow_destroy: true, reject_if: ->(attrs) { attrs["content"].blank? }

  serialize :image_urls, coder: JSON

  attr_accessor :image_urls_text

  before_validation :normalize_media

  validates :body, presence: true
  validates :kind, inclusion: { in: KINDS }
  validates :position, presence: true
  validates :correct_text_answer, presence: true, if: :free_text?
  validate :validate_choice_options
  validate :validate_video_or_images

  def single_choice?
    kind == "single_choice"
  end

  def free_text?
    kind == "free_text"
  end

  def media_gallery
    Array(image_urls).reject(&:blank?)
  end

  def normalized_correct_text_answer
    self.class.normalize_text(correct_text_answer)
  end

  def correct_for?(session_answer)
    if single_choice?
      session_answer.answer_option_id.present? && answer_options.find_by(id: session_answer.answer_option_id)&.correct?
    else
      self.class.normalize_text(session_answer.text_response) == normalized_correct_text_answer
    end
  end

  def self.normalize_text(value)
    value.to_s.strip.downcase.gsub(/\s+/, " ")
  end

  private

  def normalize_media
    lines = image_urls_text.nil? ? Array(image_urls) : image_urls_text.to_s.lines.map(&:strip)
    self.image_urls = lines.reject(&:blank?)
    self.video_url = video_url.to_s.strip.presence
  end

  def validate_choice_options
    return unless single_choice?

    valid_options = answer_options.reject(&:marked_for_destruction?).select { |option| option.content.present? }
    errors.add(:base, "Добавьте минимум два варианта ответа.") if valid_options.size < 2
    errors.add(:base, "Укажите один правильный вариант.") unless valid_options.one?(&:correct?)
  end

  def validate_video_or_images
    return if video_url.blank? || media_gallery.empty?

    errors.add(:base, "Можно указать либо несколько фото, либо одно видео.")
  end
end
