class Borrowing < ApplicationRecord
  BORROW_TIME = 30.days

  belongs_to :user
  belongs_to :book

  validates :user_id, :book_id, presence: true
  validates :borrowed_at, presence: true
  validates :due_at, presence: true

  validate :due_at_after_borrowed_at, if: -> { due_at.present? && borrowed_at.present? }
  validate :returned_at_logic, if: -> { returned_at.present? && borrowed_at.present? }
  validate :book_must_be_available

  before_validation :set_defaults, on: :create

  scope :active, -> { where(returned_at: nil) }

  private

  def set_defaults
    self.borrowed_at ||= Time.current
    self.due_at ||= self.borrowed_at + BORROW_TIME
  end

  def due_at_after_borrowed_at
    errors.add(:due_at, "must be after the borrowed date") if due_at < borrowed_at
  end

  def returned_at_logic
    errors.add(:returned_at, "cannot be before the borrowed date") if returned_at < borrowed_at
  end

  def book_must_be_available
    return unless book
    return unless new_record?

    if book.borrowed?
      errors.add(:book, "is already borrowed")
    end
  end
end