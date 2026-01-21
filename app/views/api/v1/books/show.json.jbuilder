json.partial! "/api/v1/books/book", book: @book

json.borrowing_history @book.borrowings.order(borrowed_at: :desc) do |borrowing|
  json.borrowed_at borrowing.borrowed_at
  json.returned_at borrowing.returned_at

  json.user do
    json.full_name borrowing.user.full_name
    json.email borrowing.user.email
    json.card_number borrowing.user.card_number
  end
end