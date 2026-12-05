module Isbn

  LENGTH = 12
  WEIGHTS = [1, 3].freeze

  class << self
    
    def full_isbn(input)
      isbn = normalize(input)
      isbn + check_digit(isbn).to_s
    end

    def check_digit(digits)
      sum = digits.chars.each_with_index.sum { |digit, index| digit.to_i * WEIGHTS[index % 2] }
      (10 - sum % 10) % 10
    end

    private

    def normalize(isbn_input)
      # strip spaces and hyphens to normalize into 1 format
      digits = isbn_input.to_s.delete(" -")

      unless digits.match?(/\A\d{#{LENGTH}}\z/)
        raise ArgumentError, "expected #{LENGTH} digits, got #{isbn_input.inspect}"
      end

      digits
    end

  end

end
