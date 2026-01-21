class User < ApplicationRecord
  has_many :borrowings
  has_many :books, through: :borrowings

  validates :full_name, presence: true

  validates :email,
            presence: true,
            uniqueness: { case_sensitive: false },
            format: { with: URI::MailTo::EMAIL_REGEXP }

  validates :card_number,
            presence: true,
            uniqueness: true,
            numericality: { only_integer: true },
            inclusion: { in: 100_000..999_999, message: "must be a six-digit number" }
end
