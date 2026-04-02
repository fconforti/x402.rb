# frozen_string_literal: true

module X402
  module Types
    class VerifyResponse
      attr_accessor :valid, :invalid_reason, :payer

      def initialize(valid:, invalid_reason: nil, payer: nil)
        @valid = valid
        @invalid_reason = invalid_reason
        @payer = payer
      end

      def valid?
        valid
      end

      def self.from_h(hash)
        new(
          valid: hash["isValid"],
          invalid_reason: hash["invalidReason"],
          payer: hash["payer"]
        )
      end
    end
  end
end
