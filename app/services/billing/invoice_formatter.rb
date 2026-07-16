module Billing
  class InvoiceFormatter
    def initialize(invoice)
      @invoice = invoice
    end

    def to_text
      lines = [
        "Invoice for #{invoice.user_id}",
        "Period: #{invoice.period_start.iso8601} to #{invoice.period_end.iso8601}",
        "",
        "Line items:"
      ]

      invoice.line_items.each do |item|
        lines << "- #{item.service_type}/#{item.resource_id}: #{item.quantity.to_s("F")} #{item.unit} => #{item.amount}"
      end

      lines << ""
      lines << "Service subtotals:"
      invoice.service_subtotals.sort.each do |service_type, amount|
        lines << "- #{service_type}: #{amount}"
      end

      lines << ""
      lines << "Total: #{invoice.total}"
      lines.join("\n")
    end

    private

    attr_reader :invoice
  end
end
