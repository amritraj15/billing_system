module Billing
  module PricingStrategies
    class Tiered < Base
      def price(quantity)
        remaining = decimal(quantity)
        previous_limit = decimal("0")
        total = Money.zero

        config.fetch("tiers").each do |tier|
          break if remaining <= 0

          upper_limit = tier["up_to"] && decimal(tier["up_to"])
          tier_quantity = billable_quantity(remaining, previous_limit, upper_limit)
          total += Money.new(tier_quantity * decimal(tier.fetch("rate")))
          remaining -= tier_quantity
          previous_limit = upper_limit if upper_limit
        end

        raise UnsupportedPricingType, "tiered pricing needs an open-ended final tier" if remaining.positive?

        total
      end

      private

      def billable_quantity(remaining, previous_limit, upper_limit)
        return remaining unless upper_limit

        [remaining, upper_limit - previous_limit].min
      end
    end
  end
end
