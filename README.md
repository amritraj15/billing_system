# Usage-Based Billing System

Ruby on Rails implementation of a config-driven billing engine for cloud-style resource usage.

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

## Run

```sh
bundle install
ruby bin/rake test
ruby bin/rake billing:demo
```

Or, if you prefer Bundler's executable isolation:

```sh
bundle install
bundle exec rake test
bundle exec rake billing:demo
```

The app is configured for Ruby `3.2.2`.

## Verified Commands

These commands were run in the build workspace before the Ruby version was adjusted for local use:

```sh
ruby bin/rake billing:demo
ruby bin/rake test
```

## Design

- Usage ingestion lives in `Billing::InMemoryUsageStore` behind a small store interface.
- Pricing configuration lives in `config/billing/pricing.yml`, not in calculation code.
- Pricing strategies live under `app/services/billing/pricing_strategies`.
- Invoice assembly lives in `Billing::InvoiceGenerator`.
- Money is represented with `BigDecimal` through `Billing::Money`, avoiding binary floating-point arithmetic.

## Extending Pricing

Add a new service or rate change by editing `config/billing/pricing.yml`.

Add a new billing model by creating a strategy class whose name matches the configured `billing_type`.
For example:

```yml
reports:
  billing_type: graduated_with_cap
  unit: report
```

The corresponding strategy class would be:

```ruby
Billing::PricingStrategies::GraduatedWithCap
```

No changes are needed in the existing factory or strategy classes.
