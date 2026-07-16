module Billing
  class LineItem
    attr_reader :service_type, :resource_id, :quantity, :unit, :amount

    def initialize(service_type:, resource_id:, quantity:, unit:, amount:)
      @service_type = service_type
      @resource_id = resource_id
      @quantity = quantity
      @unit = unit
      @amount = amount
    end

    def to_h
      {
        service_type: service_type,
        resource_id: resource_id,
        quantity: quantity.to_s("F"),
        unit: unit,
        amount: amount.to_h
      }
    end
  end
end
