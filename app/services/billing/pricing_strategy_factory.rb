module Billing
  class PricingStrategyFactory
    def self.build(config)
      billing_type = config.fetch("billing_type")
      strategy_name = billing_type.to_s.split("_").map(&:capitalize).join
      strategy_class = PricingStrategies.const_get(strategy_name)

      strategy_class.new(config)
    rescue KeyError
      raise UnsupportedPricingType, "pricing config is missing billing_type"
    rescue NameError
      raise UnsupportedPricingType, "no pricing strategy for #{billing_type}"
    end
  end
end
