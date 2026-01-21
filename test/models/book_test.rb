require "test_helper"

class BookTest < ActiveSupport::TestCase
  def setup
    @user = users(:john_doe)
    @book = Book.new(
      title: "The Great Gatsby",
      author: "F. Scott Fitzgerald",
      serial_number: 123456
    )
  end

  test "should be valid with correct attributes" do
    assert @book.valid?
  end

  test "should be invalid without a title" do
    @book.title = nil
    assert_not @book.valid?
  end

  test "serial_number must be exactly six digits" do
    @book.serial_number = 99999
    assert_not @book.valid?

    @book.serial_number = 1000000
    assert_not @book.valid?

    @book.serial_number = 123456
    assert @book.valid?
  end

  test "serial_number must be unique" do
    @book.save!
    duplicate_book = @book.dup
    assert_not duplicate_book.valid?
  end

  test "book status should be available by default" do
    assert @book.available?
    assert_not @book.borrowed?
    assert_equal Book::STATUS_AVAILABLE, @book.status
  end

  test "book status should be borrowed when there is an active borrowing" do
    @book.save!
    @book.borrowings.create!(user: @user, borrowed_at: Time.current)

    assert @book.borrowed?
    assert_not @book.available?
    assert_equal Book::STATUS_BORROWED, @book.status
    assert_not_nil @book.current_borrowing
  end

  test "book status should return to available after book is returned" do
    @book.save!
    borrowing = @book.borrowings.create!(user: @user, borrowed_at: 1.day.ago)

    borrowing.update!(returned_at: Time.current)

    assert @book.available?
    assert_equal Book::STATUS_AVAILABLE, @book.status
    assert_nil @book.current_borrowing
  end
end