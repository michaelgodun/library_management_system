books = [
  { title: "The Hobbit", author: "J.R.R. Tolkien", serial_number: 100001 },
  { title: "Dune", author: "Frank Herbert", serial_number: 100002 },
  { title: "Foundation", author: "Isaac Asimov", serial_number: 100003 },
  { title: "Ostatnie życzenie", author: "Andrzej Sapkowski", serial_number: 100004 },
  { title: "Neuromancer", author: "William Gibson", serial_number: 100005 },
  { title: "Brave New World", author: "Aldous Huxley", serial_number: 100006 },
  { title: "The Shining", author: "Stephen King", serial_number: 100007 }
]

books.each do |attrs|
  Book.find_or_create_by!(serial_number: attrs[:serial_number]) do |book|
    book.title  = attrs[:title]
    book.author = attrs[:author]
  end
end

users = [
  {
    full_name: "John Doe",
    email: "john@example.com",
    card_number: 100001
  },
  {
    full_name: "Jane Smith",
    email: "jane@example.com",
    card_number: 100002
  },
  {
    full_name: "Alice Walker",
    email: "alice.walker@example.com",
    card_number: 100003
  },
  {
    full_name: "Bob Miller",
    email: "bob.miller@testmail.org",
    card_number: 100004
  }
]

users.each do |attrs|
  User.find_or_create_by!(email: attrs[:email]) do |user|
    user.full_name   = attrs[:full_name]
    user.card_number = attrs[:card_number]
  end
end

hobbit = Book.find_by(serial_number: 100001)
john_doe = User.find_by(card_number: 100001)
bob_miller = User.find_by(card_number: 100004)

Borrowing.create!(user: john_doe, book: hobbit, borrowed_at: 30.days.ago, returned_at: 2.weeks.ago)
Borrowing.create!(user: bob_miller, book: hobbit, borrowed_at: 7.days.ago, returned_at: 1.day.ago)
