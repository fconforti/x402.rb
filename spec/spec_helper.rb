# frozen_string_literal: true

require "faraday"
require "x402"
require "x402/client/middleware"
require "rack/test"
require "webmock/rspec"

RSpec.configure do |config|
  config.expect_with :rspec do |expectations|
    expectations.include_chain_clauses_in_custom_matcher_descriptions = true
  end

  config.mock_with :rspec do |mocks|
    mocks.verify_partial_doubles = true
  end

  config.filter_run_when_matching :focus
  config.order = :random

  config.before do
    X402.reset_configuration!
  end
end
