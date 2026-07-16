require "yaml"

module Billing
  class PricingConfig
    DEFAULT_PATH = Rails.root.join("config/billing/pricing.yml")

    def self.load(path = DEFAULT_PATH)
      new(YAML.load_file(path))
    end

    def initialize(services)
      @services = services.transform_keys(&:to_s)
    end

    def fetch(service_type)
      @services.fetch(service_type.to_s) do
        raise ServiceNotConfigured, "no pricing configured for #{service_type}"
      end
    end
  end
end
