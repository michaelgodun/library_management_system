require "test_helper"

class DeleteBookServiceTest < ActiveSupport::TestCase

  setup do
    @user = users(:john_doe)
    @book = books(:the_hobbit)
  end

  test "should delete book successfully" do
    service = DeleteBookService.new(book: @book)
    assert_difference("Book.count", -1) do
      assert service.call
    end
  end

  test "should not delete book when book is borrowed" do
    Borrowing.create!(user: @user, book: @book, borrowed_at: 1.day.ago)

    service = DeleteBookService.new(book: @book)
    assert_difference("Book.count", 0) do
      refute service.call, "Service should return false when book is borrowed"
    end
  end
end