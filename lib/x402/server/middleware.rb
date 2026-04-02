# frozen_string_literal: true

module X402
  module Server
    # Rack middleware that gates routes behind x402 payments.
    #
    # Usage:
    #   use X402::Server::Middleware, routes: {
    #     "GET /premium" => {
    #       accepts: [{
    #         scheme: "exact",
    #         network: "eip155:84532",
    #         amount: "10000",
    #         asset: "0x036CbD53842c5426634e7929541eC2318f3dCF7e",
    #         pay_to: "0xYourAddress",
    #         max_timeout_seconds: 60,
    #         extra: { name: "USDC", version: "2" }
    #       }],
    #       description: "Premium content",
    #       mime_type: "application/json"
    #     }
    #   }
    #
    class Middleware
      def initialize(app, routes:, facilitator: nil)
        @app = app
        @routes = normalize_routes(routes)
        @facilitator = facilitator || X402::Facilitator.new
      end

      def call(env)
        route_key = "#{env["REQUEST_METHOD"]} #{env["PATH_INFO"]}"
        route_config = @routes[route_key]

        # Not a gated route — pass through
        return @app.call(env) unless route_config

        payment_header = env[Header::RACK_PAYMENT_SIGNATURE]

        # No payment provided — return 402
        unless payment_header
          return payment_required_response(env, route_config)
        end

        # Decode and verify payment
        payment_payload = Types::PaymentPayload.decode(payment_header)
        accepted = payment_payload.accepted

        # Find matching requirements
        matching = route_config[:accepts].find do |req|
          req.scheme == accepted.scheme && req.network == accepted.network
        end

        unless matching
          return payment_required_response(env, route_config,
            error: "No matching payment scheme/network")
        end

        # Verify via facilitator
        verify_result = @facilitator.verify(
          payment_payload: payment_payload,
          payment_requirements: matching
        )

        unless verify_result.valid?
          return payment_required_response(env, route_config,
            error: "Payment verification failed: #{verify_result.invalid_reason}")
        end

        # Call the downstream app
        status, headers, body = @app.call(env)

        # Settle the payment
        settlement = @facilitator.settle(
          payment_payload: payment_payload,
          payment_requirements: matching
        )

        headers[Header::PAYMENT_RESPONSE] = settlement.encode

        if settlement.success?
          [status, headers, body]
        else
          payment_required_response(env, route_config,
            error: "Settlement failed: #{settlement.error_reason}")
        end
      rescue DecodeError => e
        [400, {"content-type" => "application/json"},
          [JSON.generate({error: e.message})]]
      rescue FacilitatorError => e
        [500, {"content-type" => "application/json"},
          [JSON.generate({error: e.message})]]
      end

      private

      def payment_required_response(env, route_config, error: nil)
        payment_required = Types::PaymentRequired.new(
          resource: {
            url: "#{env["rack.url_scheme"]}://#{env["HTTP_HOST"]}#{env["PATH_INFO"]}",
            description: route_config[:description],
            mime_type: route_config[:mime_type]
          },
          accepts: route_config[:accepts],
          error: error || "#{Header::PAYMENT_SIGNATURE} header is required"
        )

        headers = {
          "content-type" => "application/json",
          Header::PAYMENT_REQUIRED => payment_required.encode
        }

        [402, headers, [JSON.generate(payment_required.to_h)]]
      end

      def normalize_routes(routes)
        routes.transform_values do |config|
          config = config.dup
          config[:accepts] = config[:accepts].map do |a|
            a.is_a?(Types::PaymentRequirements) ? a : Types::PaymentRequirements.new(**a)
          end
          config
        end
      end
    end
  end
end
