# frozen_string_literal: true

module X402
  module Client
    # Faraday middleware that automatically handles x402 payment flows.
    #
    # Usage:
    #   conn = Faraday.new("https://api.example.com") do |f|
    #     f.use X402::Client::Middleware, signer: my_signer
    #   end
    #
    # The signer must respond to #sign(payment_requirements, resource) and return
    # a PaymentPayload (or a Hash with the same structure).
    #
    class Middleware < Faraday::Middleware
      def initialize(app, signer:)
        super(app)
        @signer = signer
      end

      def call(env)
        response = @app.call(env)

        return response unless response.status == 402

        # Parse the payment requirements
        encoded = response.headers[Header::PAYMENT_REQUIRED] ||
          response.headers[Header::PAYMENT_REQUIRED.downcase]

        return response unless encoded

        payment_required = Types::PaymentRequired.decode(encoded)

        # Let the signer pick a payment option and produce a signed payload
        payment_payload = @signer.sign(payment_required)
        return response unless payment_payload

        payment_payload = if payment_payload.is_a?(Types::PaymentPayload)
          payment_payload
        else
          Types::PaymentPayload.new(**payment_payload)
        end

        # Retry the request with the payment header
        env.request_headers[Header::PAYMENT_SIGNATURE] = payment_payload.encode
        @app.call(env)
      end
    end
  end
end
