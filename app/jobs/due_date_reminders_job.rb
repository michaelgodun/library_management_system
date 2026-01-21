class DueDateRemindersJob < ApplicationJob
  queue_as :default

  def perform
    remind_upcoming(
      target_date: 3.days.from_now.to_date,
      type: "3_days_before",
      flag_column: :reminder_3_days_sent)

    remind_upcoming(
      target_date: Date.current,
      type: "due_date",
      flag_column: :reminder_today_sent)
  end

  private

  def remind_upcoming(target_date:, type:, flag_column:)
    day_range = target_date.beginning_of_day..target_date.end_of_day

    Borrowing.active
             .includes(:user, :book)
             .where(due_at: day_range)
             .where(flag_column => false)
             .find_each do |borrowing|

      BorrowingMailer.with(borrowing: borrowing, reminder_type: type).reminder_email.deliver_later

      borrowing.update!(flag_column => true)
    end
  end
end