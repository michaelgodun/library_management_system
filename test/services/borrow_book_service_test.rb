require "test_helper"

class BorrowBookServiceTest < ActiveSupport::TestCase
  setup do
    @user = users(:john_doe)
    @book = books(:the_hobbit)
  end

  test "should create borrowing successfully" do
    service = BorrowBookService.new(
      user: @user,
      book: @book
    )
    assert_difference("Borrowing.count", 1) do
      assert service.call
    end
  end

  test "should return error if book is taken" do
    Borrowing.create!(user: @user, book: @book, borrowed_at: 1.day.ago)

    service = BorrowBookService.new(
      user: @user,
      book: @book
    )
    assert_no_difference("Borrowing.count") do
      assert_not service.call
      assert_equal "Book is already borrowed", service.error
    end
  end
end