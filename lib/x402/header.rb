# frozen_string_literal: true

require "base64"
require "json"

module X402
  module Header
    PAYMENT_REQUIRED  = "PAYMENT-REQUIRED"
    PAYMENT_SIGNATURE = "PAYMENT-SIGNATURE"
    PAYMENT_RESPONSE  = "PAYMENT-RESPONSE"

    # Rack normalizes headers to HTTP_UPPER_SNAKE format
    RACK_PAYMENT_REQUIRED  = "HTTP_PAYMENT_REQUIRED"
    RACK_PAYMENT_SIGNATURE = "HTTP_PAYMENT_SIGNATURE"
    RACK_PAYMENT_RESPONSE  = "HTTP_PAYMENT_RESPONSE"

    class << self
      def encode(data)
        json = data.is_a?(String) ? data : JSON.generate(data)
        Base64.strict_encode64(json)
      end

      def decode(value)
        JSON.parse(Base64.strict_decode64(value))
      rescue ArgumentError, JSON::ParserError => e
        raise DecodeError, "Failed to decode x402 header: #{e.message}"
      end
    end
  end

  class DecodeError < StandardError; end
end
