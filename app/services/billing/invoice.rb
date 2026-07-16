module Billing
  class Invoice
    attr_reader :user_id, :period_start, :period_end, :line_items

    def initialize(user_id:, period_start:, period_end:, line_items:)
      @user_id = user_id
      @period_start = period_start
      @period_end = period_end
      @line_items = line_items.freeze
    end

    def service_subtotals
      line_items.each_with_object({}) do |line_item, subtotals|
        subtotals[line_item.service_type] ||= Money.zero
        subtotals[line_item.service_type] += line_item.amount
      end
    end

    def total
      line_items.reduce(Money.zero) { |sum, line_item| sum + line_item.amount }
    end

    def to_h
      {
        user_id: user_id,
        period_start: period_start.iso8601,
        period_end: period_end.iso8601,
        line_items: line_items.map(&:to_h),
        service_subtotals: service_subtotals.transform_values(&:to_h),
        total: total.to_h
      }
    end
  end
end
