module Billing
  module PricingStrategies
    class FixedSubscriptionOverage < Base
      def price(quantity)
        included_quantity = decimal(config.fetch("included_quantity"))
        overage_quantity = [decimal(quantity) - included_quantity, decimal("0")].max

        Money.new(config.fetch("fixed_fee")) +
          Money.new(overage_quantity * decimal(config.fetch("overage_rate")))
      end
    end
  end
end
