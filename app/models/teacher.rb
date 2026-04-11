class Teacher < ApplicationRecord
  has_secure_password

  has_many :assessments, dependent: :destroy
  has_many :school_classes, dependent: :destroy
  has_many :test_sessions, dependent: :destroy

  before_validation :normalize_email

  validates :name, presence: true
  validates :email, presence: true, uniqueness: true

  private

  def normalize_email
    self.email = email.to_s.downcase.strip
  end
end
