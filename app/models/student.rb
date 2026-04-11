class Student < ApplicationRecord
  belongs_to :school_class

  has_many :session_participants, dependent: :nullify

  validates :name, presence: true, uniqueness: { scope: :school_class_id }
end
