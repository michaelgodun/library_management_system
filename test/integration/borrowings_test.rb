require "test_helper"

class Api::V1::BorrowingsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:john_doe)
    @book = books(:the_hobbit)
  end

  test "should create borrowing and return status created" do
    assert_difference("Borrowing.count", 1) do
      post api_v1_borrowings_url,
           params: { user_id: @user.id, book_id: @book.id },
           as: :json
    end

    assert_response :created
    json_response = JSON.parse(response.body)
    assert_equal @book.id, json_response["book_id"]
  end

  test "should not create borrowing if book is already taken" do
    Borrowing.create!(user: @user, book: @book, borrowed_at: Time.current)

    assert_no_difference("Borrowing.count") do
      post api_v1_borrowings_url,
           params: { user_id: @user.id, book_id: @book.id },
           as: :json
    end

    assert_response :unprocessable_entity
    json_response = JSON.parse(response.body)
    assert_not_nil json_response["error"]
  end

  test "should return book and update status to available" do
    borrowing = Borrowing.create!(user: @user, book: @book, borrowed_at: Time.current)

    post return_book_api_v1_borrowings_url,
         params: { book_id: @book.id },
         as: :json

    assert_response :success
    borrowing.reload

    assert_not_nil borrowing.returned_at

    json_response = JSON.parse(response.body)
    assert_equal "Book returned successfully", json_response["message"]
    assert_equal "available", @book.status
  end

  test "should return error for when try to return book twice" do
    borrowing = Borrowing.create!(user: @user, book: @book, borrowed_at: Time.current)

    post return_book_api_v1_borrowings_url,
         params: { book_id: @book.id },
         as: :json

    assert_response :success
    borrowing.reload

    post return_book_api_v1_borrowings_url,
         params: { book_id: @book.id },
         as: :json

    json_response = JSON.parse(response.body)
    assert_equal "Book is already returned", json_response["error"]
    assert_response :unprocessable_entity
  end

  test "should return 404 for not existing books" do
    post return_book_api_v1_borrowings_url,
         params: { book_id: 999 },
         as: :json

    json_response = JSON.parse(response.body)
    assert_equal "Book not found", json_response["error"]
    assert_response :not_found
  end
end