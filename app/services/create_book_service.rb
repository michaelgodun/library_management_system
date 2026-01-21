class CreateBookService
  attr_reader :error, :book

  def initialize(author:, title:, serial_number:)
    @author = author
    @title = title
    @serial_number = serial_number
    @error = nil
  end

  def call
    Book.transaction do
      @book = Book.new(
        author: @author,
        title: @title,
        serial_number: @serial_number
      )
      @book.save!
    end

    @book
  rescue ActiveRecord::RecordInvalid => e
    @error = e.record.errors.full_messages.to_sentence
    false
  rescue => e
    @error = "Unexpected error: #{e.message}"
    false
  end
end