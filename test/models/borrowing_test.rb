require "test_helper"

class BorrowingTest < ActiveSupport::TestCase
  def setup
    @user = users(:john_doe)
    @book = books(:the_hobbit)
  end

  test "should set default dates on creation" do
    borrowing = Borrowing.create!(user: @user, book: @book)

    assert_not_nil borrowing.borrowed_at
    assert_not_nil borrowing.due_at
    assert_equal borrowing.borrowed_at + 30.days, borrowing.due_at
  end

  test "should be invalid if due_at is before borrowed_at" do
    borrowing = Borrowing.new(
      user: @user,
      book: @book,
      borrowed_at: Time.current,
      due_at: 1.day.ago
    )
    assert_not borrowing.valid?
    assert_includes borrowing.errors[:due_at], "must be after the borrowed date"
  end

  test "should be invalid if returned_at is before borrowed_at" do
    borrowing = Borrowing.create!(user: @user, book: @book)
    borrowing.returned_at = borrowing.borrowed_at - 1.hour

    assert_not borrowing.valid?
    assert_includes borrowing.errors[:returned_at], "cannot be before the borrowed date"
  end

  test "should not allow borrowing a book that is already borrowed" do
    Borrowing.create!(user: @user, book: @book)

    second_borrowing = Borrowing.new(user: @user, book: @book)
    @book.borrowings.reload

    assert_not second_borrowing.valid?
    assert_includes second_borrowing.errors[:book], "is already borrowed"
  end

  test "active scope should only return borrowings not yet returned" do
    active = Borrowing.create!(user: @user, book: @book)

    returned_book = books(:the_witcher)
    returned = Borrowing.create!(user: @user, book: returned_book, borrowed_at: 7.days.ago, returned_at: 1.day.ago)

    assert_includes Borrowing.active, active
    assert_not_includes Borrowing.active, returned
  end
end