module Billing
  class InMemoryUsageStore
    def initialize
      @events = []
    end

    def record(event)
      @events << event
      event
    end

    def events_for(user_id:, period_start:, period_end:)
      user_id = user_id.to_s

      @events.select do |event|
        event.user_id == user_id &&
          event.timestamp >= period_start &&
          event.timestamp < period_end
      end
    end
  end
end
