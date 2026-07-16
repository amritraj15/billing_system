# Usage-Based Billing System

A Ruby on Rails implementation of a config-driven billing engine for cloud-style resource usage.

The system records usage events for users and resources, applies service-specific pricing rules, and generates an invoice with per-resource line items, per-service subtotals, and a final total.

This is intentionally implemented as a service-layer Rails app with in-memory persistence. There is no database dependency, because persistence is out of scope for the assignment.

## Implemented Requirements

- Records usage events scoped to a `user_id`, `resource_id`, and `service_type`.
- Supports out-of-order usage ingestion.
- Generates invoices for a half-open billing period: `[period_start, period_end)`.
- Groups invoice line items by resource and service.
- Calculates service subtotals and invoice total.
- Uses `BigDecimal` for money-safe arithmetic instead of binary floating-point numbers.
- Loads pricing from external YAML config.
- Supports three pricing models:
  - Flat per-unit pricing
  - Tiered pricing
  - Fixed subscription plus overage pricing
- Allows new pricing models by adding a new strategy class and config entry, without changing existing pricing strategies.

## Required Versions

- Ruby `3.2.2`
- Rails `6.1.7.10`
- Bundler `2.x`

## Install Ruby And Rails

Using `rbenv` is recommended so this project can run on Ruby `3.2.2` without changing your system Ruby.

macOS:

```sh
brew install rbenv ruby-build
rbenv init
rbenv install 3.2.2
rbenv local 3.2.2
ruby -v
```

Ubuntu/Debian:

```sh
sudo apt update
sudo apt install -y git curl autoconf bison build-essential libssl-dev libyaml-dev libreadline-dev zlib1g-dev libncurses5-dev libffi-dev libgdbm-dev
git clone https://github.com/rbenv/rbenv.git ~/.rbenv
git clone https://github.com/rbenv/ruby-build.git ~/.rbenv/plugins/ruby-build
echo 'export PATH="$HOME/.rbenv/bin:$PATH"' >> ~/.bashrc
echo 'eval "$(rbenv init - bash)"' >> ~/.bashrc
source ~/.bashrc
rbenv install 3.2.2
rbenv local 3.2.2
ruby -v
```

Install Bundler and Rails:

```sh
gem install bundler
gem install rails -v 6.1.7.10
rails -v
```

## Quick Start

Install dependencies:

```sh
bundle install
```

Run tests:

```sh
bundle exec rake test
```

Run the sample invoice driver:

```sh
bundle exec rake billing:demo
```

Expected demo total:

```text
Total: $65.70
```

## Project Structure

```text
billing_system_rails/
├── app/services/billing/
│   ├── usage_event.rb
│   ├── in_memory_usage_store.rb
│   ├── money.rb
│   ├── pricing_config.rb
│   ├── pricing_strategy_factory.rb
│   ├── pricing_strategies/
│   │   ├── base.rb
│   │   ├── flat_per_unit.rb
│   │   ├── tiered.rb
│   │   └── fixed_subscription_overage.rb
│   ├── invoice_generator.rb
│   ├── invoice.rb
│   ├── line_item.rb
│   ├── invoice_formatter.rb
│   ├── sample_data.rb
│   └── error classes
├── config/billing/pricing.yml
├── lib/tasks/billing_demo.rake
├── test/services/billing_system_test.rb
├── Gemfile
└── README.md
```

## High-Level Flow

1. `Billing::UsageEvent` represents raw usage from a user.
2. `Billing::InMemoryUsageStore` records and retrieves usage events.
3. `Billing::PricingConfig` loads service pricing from `config/billing/pricing.yml`.
4. `Billing::InvoiceGenerator` retrieves usage for a user and billing period.
5. Usage is grouped by `[service_type, resource_id]`.
6. `Billing::PricingStrategyFactory` resolves the correct pricing strategy from config.
7. Strategy classes calculate the amount for each line item.
8. `Billing::Invoice` exposes line items, service subtotals, and total.
9. `Billing::InvoiceFormatter` prints a readable invoice for the demo task.

## Services And Models

### `Billing::UsageEvent`

Represents a single usage event.

Fields:

- `user_id`
- `resource_id`
- `service_type`
- `quantity`
- `unit`
- `timestamp`

Important behavior:

- Normalizes timestamps.
- Converts quantity to `BigDecimal`.
- Rejects missing IDs and negative quantities.

### `Billing::InMemoryUsageStore`

In-memory persistence layer for usage events.

Implemented methods:

- `record(event)` stores a usage event.
- `events_for(user_id:, period_start:, period_end:)` returns events for one user within `[start, end)`.

This class is intentionally small so it can be replaced later with a database-backed store without changing invoice generation.

### `Billing::Money`

Small value object for monetary arithmetic.

Implemented behavior:

- Stores amounts with `BigDecimal`.
- Supports addition, subtraction, multiplication, and comparison.
- Formats display values as currency strings, for example `$65.70`.

### `Billing::PricingConfig`

Loads pricing rules from YAML.

Implemented methods:

- `PricingConfig.load(path = DEFAULT_PATH)` loads `config/billing/pricing.yml`.
- `fetch(service_type)` returns config for a service or raises an error.

### `Billing::PricingStrategyFactory`

Resolves a strategy class from config.

Example:

```yml
billing_type: flat_per_unit
```

Resolves to:

```ruby
Billing::PricingStrategies::FlatPerUnit
```

There is no switch statement. This is what allows new pricing models to be added without modifying existing pricing logic.

### Pricing Strategies

All pricing strategies implement:

```ruby
price(quantity)
```

Implemented strategies:

- `Billing::PricingStrategies::FlatPerUnit`
  - Multiplies usage quantity by a configured unit rate.
- `Billing::PricingStrategies::Tiered`
  - Applies tier rates across quantity ranges.
  - Example: first 100 units at one rate, next 900 at another, beyond that at another.
- `Billing::PricingStrategies::FixedSubscriptionOverage`
  - Adds a fixed monthly fee.
  - Includes a configured usage allowance.
  - Charges an overage rate for usage above the allowance.

### `Billing::InvoiceGenerator`

Main application service for invoice generation.

Implemented method:

```ruby
generate(user_id:, period_start:, period_end:)
```

Responsibilities:

- Fetches usage from the store.
- Enforces the half-open period boundary `[start, end)`.
- Groups usage by service and resource.
- Validates that event units match service config units.
- Applies the correct pricing strategy.
- Returns a `Billing::Invoice`.

### `Billing::Invoice`

Represents the final invoice.

Implemented methods:

- `line_items`
- `service_subtotals`
- `total`
- `to_h`

### `Billing::LineItem`

Represents one invoice line item for a resource and service.

Fields:

- `service_type`
- `resource_id`
- `quantity`
- `unit`
- `amount`

### `Billing::InvoiceFormatter`

Formats an invoice for command-line output.

Implemented method:

```ruby
to_text
```

### `Billing::SampleData`

Provides sample data for the driver task.

It demonstrates:

- Two users
- Three services
- Out-of-order usage events
- Usage exactly at `period_start`, which is included
- Usage exactly at `period_end`, which is excluded

## Pricing Configuration

Pricing lives in:

```text
config/billing/pricing.yml
```

Current config:

```yml
storage:
  billing_type: flat_per_unit
  unit: gb_hour
  rate: "0.02"

compute:
  billing_type: tiered
  unit: hour
  tiers:
    - up_to: "100"
      rate: "0.10"
    - up_to: "1000"
      rate: "0.08"
    - up_to:
      rate: "0.05"

api:
  billing_type: fixed_subscription_overage
  unit: call
  fixed_fee: "50.00"
  included_quantity: "1000000"
  overage_rate: "0.001"
```

All numeric values are strings so they load cleanly into `BigDecimal`.

## Demo Invoice

Run:

```sh
bundle exec rake billing:demo
```

Sample output:

```text
Invoice for user-1
Period: 2026-06-01T00:00:00Z to 2026-07-01T00:00:00Z

Line items:
- api/api-key-a: 1000500.0 call => $50.50
- compute/vm-a: 150.0 hour => $14.00
- storage/disk-a: 60.0 gb_hour => $1.20

Service subtotals:
- api: $50.50
- compute: $14.00
- storage: $1.20

Total: $65.70
```

## Tests

Run:

```sh
bundle exec rake test
```

Test coverage includes:

- Invoice total and service subtotals
- Half-open period boundary behavior
- Ignoring other users
- Tiered arithmetic
- Fixed subscription plus overage
- Unit mismatch validation
- Adding a new billing type without changing existing factory or strategy code

## Extending Pricing

To add a new service using an existing billing type, only edit `config/billing/pricing.yml`.

Example:

```yml
backups:
  billing_type: flat_per_unit
  unit: gb
  rate: "0.03"
```

To add a new billing type, create a new strategy class whose name matches the configured `billing_type`.

Example config:

```yml
reports:
  billing_type: graduated_with_cap
  unit: report
  tiers:
    - up_to: "100"
      rate: "0.50"
  cap: "100.00"
```

Expected class:

```ruby
module Billing
  module PricingStrategies
    class GraduatedWithCap < Base
      def price(quantity)
        # Implement pricing here.
      end
    end
  end
end
```

No existing pricing strategy needs to be modified.

## Important Design Notes

- The store is behind a small interface and can be swapped for a database-backed store later.
- The calculation engine does not hardcode service rates.
- Usage event order does not affect invoice correctness.
- Invoice formatting is separate from invoice calculation.
- Rails is used as the application structure and autoloading layer; this is not a web/API app.
