# frozen_string_literal: true

require_relative "lib/x402/version"

Gem::Specification.new do |spec|
  spec.name = "x402.rb"
  spec.version = X402::VERSION
  spec.authors = ["Filippo"]
  spec.summary = "Ruby implementation of the x402 payment protocol"
  spec.description = "Enables HTTP 402-based on-chain payments for APIs and services " \
    "using the x402 open standard. Includes Rack server middleware, " \
    "Faraday client middleware, and a facilitator API client."
  spec.homepage = "https://github.com/filippo/x402.rb"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.1"

  spec.files = Dir["lib/**/*.rb", "LICENSE", "README.md"]
  spec.require_paths = ["lib"]

  spec.add_dependency "base64"
  spec.add_dependency "faraday", ">= 1.0"

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = spec.homepage
end
