require "time"

module Billing
  class UsageEvent
    attr_reader :user_id, :resource_id, :service_type, :quantity, :unit, :timestamp

    def initialize(user_id:, resource_id:, service_type:, quantity:, unit:, timestamp:)
      @user_id = required_string(user_id, "user_id")
      @resource_id = required_string(resource_id, "resource_id")
      @service_type = required_string(service_type, "service_type")
      @quantity = Money.decimal(quantity)
      @unit = required_string(unit, "unit")
      @timestamp = normalize_timestamp(timestamp)

      raise InvalidUsageEvent, "quantity must be non-negative" if @quantity.negative?
    end

    private

    def required_string(value, name)
      text = value.to_s
      raise InvalidUsageEvent, "#{name} is required" if text.strip.empty?

      text
    end

    def normalize_timestamp(value)
      return value if value.is_a?(Time)

      Time.parse(value.to_s)
    rescue ArgumentError
      raise InvalidUsageEvent, "timestamp is invalid"
    end
  end
end
