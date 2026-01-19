class Book < ApplicationRecord
  belongs_to :user, optional: true

  validates :title, :author, presence: true
  validates :serial_number,
            presence: true,
            uniqueness: true,
            inclusion: { in: 100_000..999_999, message: "must be a six-digit number" }

  def borrowed?
    user_id.present?
  end

end
