module Billing
  class InvoiceGenerator
    def initialize(usage_store:, pricing_config:)
      @usage_store = usage_store
      @pricing_config = pricing_config
    end

    def generate(user_id:, period_start:, period_end:)
      events = usage_store.events_for(
        user_id: user_id,
        period_start: period_start,
        period_end: period_end
      )

      Invoice.new(
        user_id: user_id.to_s,
        period_start: period_start,
        period_end: period_end,
        line_items: build_line_items(events)
      )
    end

    private

    attr_reader :usage_store, :pricing_config

    def build_line_items(events)
      grouped_usage(events).sort.map do |(service_type, resource_id), usage|
        config = pricing_config.fetch(service_type)
        strategy = PricingStrategyFactory.build(config)

        LineItem.new(
          service_type: service_type,
          resource_id: resource_id,
          quantity: usage.fetch(:quantity),
          unit: usage.fetch(:unit),
          amount: strategy.price(usage.fetch(:quantity))
        )
      end
    end

    def grouped_usage(events)
      events.each_with_object({}) do |event, groups|
        config = pricing_config.fetch(event.service_type)
        expected_unit = config.fetch("unit")
        raise UnitMismatch, "#{event.service_type} expects #{expected_unit}, got #{event.unit}" unless event.unit == expected_unit

        key = [event.service_type, event.resource_id]
        groups[key] ||= { quantity: Money.decimal("0"), unit: event.unit }
        groups[key][:quantity] += event.quantity
      end
    end
  end
end
