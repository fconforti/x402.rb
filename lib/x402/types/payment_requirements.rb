# frozen_string_literal: true

module X402
  module Types
    class PaymentRequirements
      attr_accessor :scheme, :network, :amount, :asset, :pay_to,
        :max_timeout_seconds, :extra

      def initialize(scheme:, network:, amount:, asset:, pay_to:,
        max_timeout_seconds: 60, extra: nil)
        @scheme = scheme
        @network = network
        @amount = amount.to_s
        @asset = asset
        @pay_to = pay_to
        @max_timeout_seconds = max_timeout_seconds
        @extra = extra
      end

      def to_h
        h = {
          scheme: scheme,
          network: network,
          amount: amount,
          asset: asset,
          payTo: pay_to,
          maxTimeoutSeconds: max_timeout_seconds
        }
        h[:extra] = extra if extra
        h
      end

      def self.from_h(hash)
        return nil if hash.nil?

        new(
          scheme: hash["scheme"],
          network: hash["network"],
          amount: hash["amount"],
          asset: hash["asset"],
          pay_to: hash["payTo"],
          max_timeout_seconds: hash["maxTimeoutSeconds"] || 60,
          extra: hash["extra"]
        )
      end
    end
  end
end
