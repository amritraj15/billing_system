namespace :billing do
  desc "Print a sample usage-based invoice"
  task demo: :environment do
    generator = Billing::InvoiceGenerator.new(
      usage_store: Billing::SampleData.build_store,
      pricing_config: Billing::PricingConfig.load
    )

    invoice = generator.generate(
      user_id: "user-1",
      period_start: Billing::SampleData::PERIOD_START,
      period_end: Billing::SampleData::PERIOD_END
    )

    puts Billing::InvoiceFormatter.new(invoice).to_text
  end
end
