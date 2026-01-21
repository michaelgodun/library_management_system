class ReturnBookService
  attr_reader :error

  def initialize(book:)
    @book = book
    @error = nil
  end

  def call
    @book.with_lock do
      if @book.available?
        @error = "Book is already returned"
        return false
      end

      @book.current_borrowing.update!(returned_at: Time.current)
    end

    true
  rescue ActiveRecord::RecordInvalid => e
    @error = e.message
    false
  rescue => e
    @error = "Unexpected error: #{e.message}"
    false
  end
end