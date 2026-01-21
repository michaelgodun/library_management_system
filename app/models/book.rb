class Book < ApplicationRecord
  has_many :borrowings, dependent: :destroy
  has_many :users, through: :borrowings

  validates :title, :author, presence: true
  validates :serial_number,
            presence: true,
            uniqueness: true,
            inclusion: { in: 100_000..999_999, message: "must be a six-digit number" }

  STATUS_AVAILABLE = "available".freeze
  STATUS_BORROWED = "borrowed".freeze

  def current_borrowing
    borrowings.find { |b| b.returned_at.nil? }
  end

  def borrowed?
    current_borrowing.present?
  end

  def available?
    !borrowed?
  end

  def status
    borrowed? ? STATUS_BORROWED : STATUS_AVAILABLE
  end

end
