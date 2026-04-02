# frozen_string_literal: true

require "net/http"
require "uri"
require "json"

module X402
  class Facilitator
    attr_reader :base_url

    def initialize(base_url: nil)
      @base_url = base_url || X402.configuration.facilitator_url
    end

    # Verify a payment authorization without executing it.
    #
    # @param payment_payload [PaymentPayload, Hash] the client's payment payload
    # @param payment_requirements [PaymentRequirements, Hash] the requirements to verify against
    # @return [Types::VerifyResponse]
    def verify(payment_payload:, payment_requirements:)
      body = {
        x402Version: X402.configuration.x402_version,
        paymentPayload: normalize(payment_payload),
        paymentRequirements: normalize(payment_requirements)
      }

      response = post("/verify", body)
      Types::VerifyResponse.from_h(response)
    end

    # Settle (execute) a verified payment on-chain.
    #
    # @param payment_payload [PaymentPayload, Hash] the client's payment payload
    # @param payment_requirements [PaymentRequirements, Hash] the requirements that were accepted
    # @return [Types::SettlementResponse]
    def settle(payment_payload:, payment_requirements:)
      body = {
        x402Version: X402.configuration.x402_version,
        paymentPayload: normalize(payment_payload),
        paymentRequirements: normalize(payment_requirements)
      }

      response = post("/settle", body)
      Types::SettlementResponse.from_h(response)
    end

    # Get supported schemes, networks, and extensions.
    #
    # @return [Hash]
    def supported
      get("/supported")
    end

    private

    def normalize(obj)
      obj.respond_to?(:to_h) ? obj.to_h : obj
    end

    def post(path, body)
      uri = URI.parse("#{base_url.chomp("/")}#{path}")
      request = Net::HTTP::Post.new(uri)
      request["Content-Type"] = "application/json"
      request.body = JSON.generate(body)

      execute(uri, request)
    end

    def get(path)
      uri = URI.parse("#{base_url.chomp("/")}#{path}")
      request = Net::HTTP::Get.new(uri)
      request["Accept"] = "application/json"

      execute(uri, request)
    end

    def execute(uri, request)
      http = Net::HTTP.new(uri.host, uri.port)
      http.use_ssl = uri.scheme == "https"

      response = http.request(request)

      unless response.is_a?(Net::HTTPSuccess)
        raise FacilitatorError, "Facilitator returned #{response.code}: #{response.body}"
      end

      JSON.parse(response.body)
    rescue JSON::ParserError => e
      raise FacilitatorError, "Invalid JSON from facilitator: #{e.message}"
    end
  end

  class FacilitatorError < StandardError; end
end
