require "test_helper"

class BillingSystemTest < Minitest::Test
  def setup
    @pricing_config = Billing::PricingConfig.load
    @store = Billing::SampleData.build_store
    @generator = Billing::InvoiceGenerator.new(
      usage_store: @store,
      pricing_config: @pricing_config
    )
  end

  def test_generates_invoice_from_usage_inside_half_open_period
    invoice = @generator.generate(
      user_id: "user-1",
      period_start: Billing::SampleData::PERIOD_START,
      period_end: Billing::SampleData::PERIOD_END
    )

    assert_equal 3, invoice.line_items.size
    assert_equal "$65.70", invoice.total.to_s
    assert_equal "$50.50", invoice.service_subtotals.fetch("api").to_s
    assert_equal "$14.00", invoice.service_subtotals.fetch("compute").to_s
    assert_equal "$1.20", invoice.service_subtotals.fetch("storage").to_s
  end

  def test_ignores_other_users_and_events_at_period_end
    invoice = @generator.generate(
      user_id: "user-1",
      period_start: Billing::SampleData::PERIOD_START,
      period_end: Billing::SampleData::PERIOD_END
    )

    storage_line = invoice.line_items.find { |item| item.service_type == "storage" }

    assert_equal "60.0", storage_line.quantity.to_s("F")
  end

  def test_strategy_factory_resolves_new_billing_type_without_existing_changes
    stub_const = Class.new(Billing::PricingStrategies::Base) do
      def price(quantity)
        Billing::Money.new(decimal(quantity) * decimal(config.fetch("rate")))
      end
    end

    Billing::PricingStrategies.const_set(:EchoRate, stub_const)
    strategy = Billing::PricingStrategyFactory.build(
      "billing_type" => "echo_rate",
      "rate" => "2.50"
    )

    assert_equal "$10.00", strategy.price("4").to_s
  ensure
    Billing::PricingStrategies.send(:remove_const, :EchoRate) if Billing::PricingStrategies.const_defined?(:EchoRate)
  end

  def test_rejects_usage_units_that_do_not_match_service_config
    @store.record(
      Billing::UsageEvent.new(
        user_id: "user-1",
        resource_id: "disk-a",
        service_type: "storage",
        quantity: "1",
        unit: "byte",
        timestamp: Time.utc(2026, 6, 12)
      )
    )

    assert_raises(Billing::UnitMismatch) do
      @generator.generate(
        user_id: "user-1",
        period_start: Billing::SampleData::PERIOD_START,
        period_end: Billing::SampleData::PERIOD_END
      )
    end
  end
end
