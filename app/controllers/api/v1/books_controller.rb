class Api::V1::BooksController < ApplicationController
  before_action :set_book, only: %i[show destroy]

  def index
    @books = Book.all
  end

  def show

  end

  def create
    service = CreateBookService.new(**book_params.to_h.symbolize_keys)
    @book = service.call
    if @book
      render :show, status: :created
    else
      render json: { error: service.error }, status: :unprocessable_entity
    end
  end

  def destroy
    service = DeleteBookService.new(book: @book)
    if service.call
      head :no_content
    else
      render json: { error: service.error }, status: :unprocessable_entity
    end
  end

  private

  def set_book
    if action_name == "show"
      @book = Book.includes(borrowings: :user).find(params[:id])
    else
      @book = Book.find(params[:id])
    end
  end

  def book_params
    params.require(:book).permit(:title, :author, :serial_number)
  end
end