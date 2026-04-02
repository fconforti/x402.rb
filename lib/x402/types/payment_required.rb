# frozen_string_literal: true

module X402
  module Types
    class PaymentRequired
      attr_accessor :x402_version, :error, :resource, :accepts, :extensions

      def initialize(resource:, accepts:, error: nil, x402_version: nil, extensions: nil)
        @x402_version = x402_version || X402.configuration.x402_version
        @error = error
        @resource = resource.is_a?(ResourceInfo) ? resource : ResourceInfo.new(**resource)
        @accepts = accepts.map do |a|
          a.is_a?(PaymentRequirements) ? a : PaymentRequirements.new(**a)
        end
        @extensions = extensions
      end

      def to_h
        h = {
          x402Version: x402_version,
          resource: resource.to_h,
          accepts: accepts.map(&:to_h)
        }
        h[:error] = error if error
        h[:extensions] = extensions if extensions
        h
      end

      def encode
        Header.encode(to_h)
      end

      def self.from_h(hash)
        new(
          x402_version: hash["x402Version"],
          error: hash["error"],
          resource: ResourceInfo.from_h(hash["resource"]),
          accepts: (hash["accepts"] || []).map { |a| PaymentRequirements.from_h(a) },
          extensions: hash["extensions"]
        )
      end

      def self.decode(encoded_string)
        from_h(Header.decode(encoded_string))
      end
    end
  end
end
