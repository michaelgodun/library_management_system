require "test_helper"

class CreateBookServiceTest < ActiveSupport::TestCase


  test "should create book successfully" do
    service = CreateBookService.new(
      author: "SOME AUTHOR",
      title: "SOME TITLE",
      serial_number: 123123
    )
    assert_difference("Book.count", 1) do
      assert service.call
    end
  end

  test "should return error if author not provided" do
    service = CreateBookService.new(
      author: nil,
      title: "SOME TITLE",
      serial_number: 123123
    )
    assert_no_difference("Book.count") do
      assert_not service.call
      assert_equal "Author can't be blank", service.error
    end
  end

  test "should return error if title not provided" do
    service = CreateBookService.new(
      author: "SOME AUTHOR",
      title: nil,
      serial_number: "123123"
    )
    assert_no_difference("Book.count") do
      assert_not service.call
      assert_equal "Title can't be blank", service.error
    end
  end

  test "should return error if serial number not provided" do
    service = CreateBookService.new(
      author: "SOME AUTHOR",
      title: "SOME TITLE",
      serial_number: nil
    )
    assert_no_difference("Book.count") do
      assert_not service.call
      assert_equal "Serial number can't be blank and Serial number must be a six-digit number", service.error
    end
  end

  test "should return error if serial number not valid" do
    service = CreateBookService.new(
      author: "SOME AUTHOR",
      title: "SOME TITLE",
      serial_number: 123
    )
    assert_no_difference("Book.count") do
      assert_not service.call
      assert_equal "Serial number must be a six-digit number", service.error
    end
  end
end