require "minitest/autorun"
require_relative "isbn"

class IsbnTest < Minitest::Test
  # --- full_isbn: the happy path ---

  def test_matches_the_example_in_the_task
    assert_equal "9780143007234", Isbn.full_isbn("978014300723")
  end

  def test_returns_the_full_isbn_for_a_known_book
    assert_equal "9780310368908", Isbn.full_isbn("978031036890")
  end

  def test_works_for_the_979_prefix
    assert_equal "9798217306213", Isbn.full_isbn("979821730621")
  end

  def test_check_digit_is_zero_when_the_sum_is_a_multiple_of_ten
    # 9*1 + 7*3 + 8*1 + 0*3 + 2*1 = 40, so (10 - 0) % 10 = 0, not 10
    assert_equal "9780200000000", Isbn.full_isbn("978020000000")
  end

  def test_ignores_hyphens_and_spaces
    assert_equal "9780310368908", Isbn.full_isbn("978-0-310-36890")
    assert_equal "9780310368908", Isbn.full_isbn("978 0310 36890")
  end

  def test_accepts_an_integer
    assert_equal "9780310368908", Isbn.full_isbn(978031036890)
  end

  # --- full_isbn: bad input ---

  def test_rejects_anything_that_is_not_exactly_12_digits
    {
      "too short"        => "97803103689",
      "too long (13)"    => "9780310368908",
      "letters"          => "97803103689X",
      "e-book suffix"    => "978006347882E",
      "text after"       => "978037441813  SPANISH EDITION",
      "blank"            => "",
      "nil"              => nil
    }.each do |name, input|
      error = assert_raises(ArgumentError, name) { Isbn.full_isbn(input) }
      assert_match(/expected 12 digits/, error.message, name)
    end
  end

  # --- check_digit on its own ---

  def test_check_digit
    assert_equal 8, Isbn.check_digit("978031036890")
  end
end
