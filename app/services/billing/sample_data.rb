module Billing
  class SampleData
    PERIOD_START = Time.utc(2026, 6, 1)
    PERIOD_END = Time.utc(2026, 7, 1)

    def self.build_store
      store = InMemoryUsageStore.new

      [
        event("user-1", "vm-a", "compute", "30", "hour", Time.utc(2026, 6, 20)),
        event("user-2", "vm-b", "compute", "10", "hour", Time.utc(2026, 6, 15)),
        event("user-1", "disk-a", "storage", "999", "gb_hour", PERIOD_END),
        event("user-1", "api-key-a", "api", "1000500", "call", Time.utc(2026, 6, 8)),
        event("user-1", "disk-a", "storage", "50", "gb_hour", Time.utc(2026, 6, 10)),
        event("user-1", "disk-a", "storage", "10", "gb_hour", PERIOD_START),
        event("user-1", "vm-a", "compute", "120", "hour", Time.utc(2026, 6, 3))
      ].each { |usage_event| store.record(usage_event) }

      store
    end

    def self.event(user_id, resource_id, service_type, quantity, unit, timestamp)
      UsageEvent.new(
        user_id: user_id,
        resource_id: resource_id,
        service_type: service_type,
        quantity: quantity,
        unit: unit,
        timestamp: timestamp
      )
    end
  end
end
