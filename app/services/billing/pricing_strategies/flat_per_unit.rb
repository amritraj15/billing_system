module Billing
  module PricingStrategies
    class FlatPerUnit < Base
      def price(quantity)
        Money.new(decimal(quantity) * decimal(config.fetch("rate")))
      end
    end
  end
end
