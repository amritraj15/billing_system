module Billing
  module PricingStrategies
    class Base
      attr_reader :config

      def initialize(config)
        @config = config
      end

      private

      def decimal(value)
        Money.decimal(value)
      end
    end
  end
end
