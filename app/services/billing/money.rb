require "bigdecimal"

module Billing
  class Money
    include Comparable

    attr_reader :amount

    def initialize(amount)
      @amount = self.class.decimal(amount)
    end

    def self.zero
      new("0")
    end

    def self.decimal(value)
      return value if value.is_a?(BigDecimal)

      BigDecimal(value.to_s)
    end

    def +(other)
      self.class.new(amount + coerce_money(other).amount)
    end

    def -(other)
      self.class.new(amount - coerce_money(other).amount)
    end

    def *(multiplier)
      self.class.new(amount * self.class.decimal(multiplier))
    end

    def <=>(other)
      amount <=> coerce_money(other).amount
    end

    def to_s
      rounded = amount.round(2, BigDecimal::ROUND_HALF_UP)
      sign = rounded.negative? ? "-" : ""
      cents = (rounded.abs * 100).to_i
      dollars = cents / 100
      remainder = cents % 100

      "#{sign}$#{dollars}.#{remainder.to_s.rjust(2, "0")}"
    end

    def to_h
      { amount: amount.to_s("F"), formatted: to_s }
    end

    protected

    def coerce_money(value)
      value.is_a?(Money) ? value : self.class.new(value)
    end
  end
end
