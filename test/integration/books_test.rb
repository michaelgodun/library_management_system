require "test_helper"

class BooksTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:john_doe)
    @the_hobbit = books(:the_hobbit)
  end

  test "should get index" do
    get api_v1_books_url, as: :json
    assert_response :success

    json_response = JSON.parse(response.body)
    assert_kind_of Array, json_response
    assert_equal Book.count, json_response.length

    json_response.each do |book_json|
      assert_includes book_json.keys, "status", "JSON response should include book status"
      assert_includes ["available", "borrowed"], book_json["status"], "Status must be either available or borrowed"
    end
  end

  test "should create book" do
    new_book_params = {
      book: {
        title: "The Silmarillion",
        author: "J.R.R. Tolkien",
        serial_number: 999999
      }
    }
    assert_difference("Book.count", 1) do
      post api_v1_books_url, params: new_book_params, as: :json
    end

    assert_response :created
  end

  test "should show book" do
    get api_v1_book_url(@the_hobbit), as: :json
    assert_response :success

    json_response = JSON.parse(response.body)
    assert_equal @the_hobbit.title, json_response["title"]
    assert_equal @the_hobbit.serial_number, json_response["serial_number"]
  end

  test "should return complete history with multiple different users" do
    user1 = users(:john_doe)
    user2 = users(:jane_smith)
    user3 = users(:bob_miller)

    b1 = Borrowing.create!(book: @the_hobbit, user: user1, borrowed_at: 2.months.ago, returned_at: 1.month.ago)
    b2 = Borrowing.create!(book: @the_hobbit, user: user2, borrowed_at: 2.weeks.ago, returned_at: 1.week.ago)
    b3 = Borrowing.create!(book: @the_hobbit, user: user3, borrowed_at: 3.days.ago)

    get api_v1_book_url(@the_hobbit), as: :json
    assert_response :success

    json_response = JSON.parse(response.body)
    history = json_response["borrowing_history"]

    assert_equal @the_hobbit.borrowings.count, history.length

    latest_entry = history.first
    assert_equal user3.email, latest_entry["user"]["email"]
    assert_equal user3.full_name, latest_entry["user"]["full_name"]

    older_entry = history.second
    assert_equal user2.email, older_entry["user"]["email"]
    assert_equal user2.full_name, older_entry["user"]["full_name"]
  end

  test "should destroy book" do
    assert_difference("Book.count", -1) do
      delete api_v1_book_url(@the_hobbit), as: :json
    end

    assert_response :no_content
  end

  test "should not destroy book if it's borrowed" do
    Borrowing.create!(user: @user, book: @the_hobbit, borrowed_at: 1.day.ago)

    assert_difference("Book.count", 0) do
      delete api_v1_book_url(@the_hobbit), as: :json
    end

    assert_response :unprocessable_entity
  end

  test "should not create book with invalid serial_number" do
    invalid_params = { book: { title: "Bad", author: "Author", serial_number: 123 } }

    assert_no_difference("Book.count") do
      post api_v1_books_url, params: invalid_params, as: :json
    end

    assert_response :unprocessable_entity
  end

  test "should not create book with not unique serial_number" do
    invalid_params = { book: { title: "Bad", author: "Author", serial_number: 100001 } }

    assert_no_difference("Book.count") do
      post api_v1_books_url, params: invalid_params, as: :json
    end

    assert_response :unprocessable_entity
  end
end
