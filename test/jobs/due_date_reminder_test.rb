require "test_helper"

class DueDateRemindersJobTest < ActiveJob::TestCase
  include ActionMailer::TestHelper

  setup do
    @user = users(:john_doe)
    @the_hobbit = books(:the_hobbit)
    @the_witcher = books(:the_witcher)
    @dune = books(:dune)
  end

  test "should enqueue emails for both 3-day and same-day reminders" do
    three_days_borrowing = Borrowing.create!(
      user: @user,
      book: @the_hobbit,
      borrowed_at: 27.days.ago,
      due_at: 3.days.from_now.to_date,
      reminder_3_days_sent: false
    )

    three_days_borrowing_2 = Borrowing.create!(
      user: @user,
      book: @dune,
      borrowed_at: 27.days.ago,
      due_at: 3.days.from_now.to_date,
      reminder_3_days_sent: false
    )

    today_borrowing = Borrowing.create!(
      user: @user,
      book: @the_witcher,
      borrowed_at: 30.days.ago,
      due_at: Date.current,
      reminder_today_sent: false
    )

    assert_enqueued_emails 3 do
      DueDateRemindersJob.perform_now
    end

    assert three_days_borrowing.reload.reminder_3_days_sent, "3-day reminder flag should be true"
    assert three_days_borrowing_2.reload.reminder_3_days_sent, "3-day reminder flag should be true"
    assert today_borrowing.reload.reminder_today_sent, "Today reminder flag should be true"
  end

  test "should not enqueue email if reminder has already been sent" do
    Borrowing.create!(
      user: @user,
      book: @the_witcher,
      borrowed_at: 30.days.ago,
      due_at: Date.current,
      reminder_today_sent: true
    )

    assert_enqueued_emails 0 do
      DueDateRemindersJob.perform_now
    end
  end

  test "should not enqueue email if the due date does not match target dates" do
    Borrowing.create!(
      user: @user,
      book: @the_witcher,
      due_at: 5.days.from_now.to_date,
      reminder_3_days_sent: false
    )

    assert_enqueued_emails 0 do
      DueDateRemindersJob.perform_now
    end
  end
end