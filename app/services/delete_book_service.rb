class DeleteBookService
  attr_reader :error, :book

  def initialize(book:)
    @book = book
    @error = nil
  end

  def call
    if @book.borrowings.exists?
      @error = "Cannot delete a borrowed book."
      return false
    end

    @book.destroy!
    true
  rescue ActiveRecord::RecordNotDestroyed => e
    @error = e.record.errors.full_messages.to_sentence
    false
  rescue ActiveRecord::InvalidForeignKey
    @error = "Cannot delete book because of database constraints."
    false
  rescue StandardError => e
    @error = "Unexpected error: #{e.message}"
    false
  end
end