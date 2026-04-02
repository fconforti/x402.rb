# frozen_string_literal: true

module X402
  module Types
    class PaymentPayload
      attr_accessor :x402_version, :resource, :accepted, :payload, :extensions

      def initialize(accepted:, payload:, resource: nil, x402_version: nil, extensions: nil)
        @x402_version = x402_version || X402.configuration.x402_version
        @resource = if resource.is_a?(Hash)
          ResourceInfo.new(**resource)
        else
          resource
        end
        @accepted = if accepted.is_a?(Hash)
          PaymentRequirements.new(**accepted)
        else
          accepted
        end
        @payload = payload
        @extensions = extensions
      end

      def to_h
        h = {
          x402Version: x402_version,
          accepted: accepted.to_h,
          payload: payload
        }
        h[:resource] = resource.to_h if resource
        h[:extensions] = extensions if extensions
        h
      end

      def encode
        Header.encode(to_h)
      end

      def self.from_h(hash)
        new(
          x402_version: hash["x402Version"],
          resource: ResourceInfo.from_h(hash["resource"]),
          accepted: PaymentRequirements.from_h(hash["accepted"]),
          payload: hash["payload"],
          extensions: hash["extensions"]
        )
      end

      def self.decode(encoded_string)
        from_h(Header.decode(encoded_string))
      end
    end
  end
end
