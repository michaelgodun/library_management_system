class Api::V1::BorrowingsController < ApplicationController
  rescue_from ActiveRecord::RecordNotFound, with: :record_not_found

  def create
    user = User.find(params[:user_id])
    book = Book.find(params[:book_id])

    service = BorrowBookService.new(
      user: user,
      book: book
    )
    result = service.call

    if result
      render json: result, status: :created
    else
      render json: { error: service.error }, status: :unprocessable_entity
    end
  end

  def return_book
    book = Book.find(params[:book_id])
    service = ReturnBookService.new(book: book)
    result = service.call

    if result
      render json: { message: "Book returned successfully", status: :ok }
    else
      render json: { error: service.error }, status: :unprocessable_entity
    end
  end

  private

  def record_not_found(error)
    render json: { error: "#{error.model} not found" }, status: :not_found
  end
end