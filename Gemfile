source "https://rubygems.org"

ruby "4.0.10"

gem "rails", "~> 8.1.4", ">= 8.1.4.1"
gem "rack", "3.2.9"
gem "propshaft"
gem "pg", "~> 1.6"
gem "puma", ">= 8.0.3", "< 9.0"
gem "delayed_job_active_record", "~> 4.1"
gem "importmap-rails"
gem "jbuilder"
gem "bcrypt", "~> 3.1"
gem "tzinfo-data", platforms: %i[ windows jruby ]
gem "bootsnap", require: false
gem "kamal", require: false
gem "thruster", require: false
gem "image_processing", "2.0.3"

group :development, :test do
  gem "debug", platforms: %i[ mri windows ], require: "debug/prelude"
  gem "bundler-audit", require: false
  gem "brakeman", require: false
  gem "rubocop-rails-omakase", require: false
  gem "minitest"
  gem "simplecov", require: false
  gem "rspec-rails", "~> 8.0", require: false
  gem "cucumber-rails", "~> 4.1", require: false
  gem "capybara", "~> 3.40", require: false
  gem "database_cleaner-active_record", "~> 2.2", require: false
end

group :test do
  gem "cuprite", "~> 0.17", require: false
end

group :development do
  gem "web-console"
  gem "rubocop", require: false
end

gem "syntax_tree", "~> 6.3"

gem "selenium-webdriver", "~> 4.54", group: :test
