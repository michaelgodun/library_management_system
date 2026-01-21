class BorrowBookService
  attr_reader :error

  def initialize(user:, book:)
    @user = user
    @book = book
    @error = nil
  end

  def call
    @book.with_lock do
      if @book.borrowings.where(returned_at: nil).exists?
        @error = "Book is already borrowed"
        return false
      end

      @borrowing = Borrowing.create!(
        user: @user,
        book: @book,
        borrowed_at: Time.current
      )
    end

    @borrowing
  rescue ActiveRecord::RecordInvalid => e
    @error = e.message
    false
  rescue => e
    @error = "Unexpected error: #{e.message}"
    false
  end
end