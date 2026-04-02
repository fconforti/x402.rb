# frozen_string_literal: true

module X402
  module Types
    class SettlementResponse
      attr_accessor :success, :error_reason, :payer, :transaction,
        :network, :amount, :extensions

      def initialize(success:, transaction:, network:, payer: nil,
        error_reason: nil, amount: nil, extensions: nil)
        @success = success
        @transaction = transaction
        @network = network
        @payer = payer
        @error_reason = error_reason
        @amount = amount
        @extensions = extensions
      end

      def success?
        success
      end

      def to_h
        h = {
          success: success,
          transaction: transaction,
          network: network
        }
        h[:errorReason] = error_reason if error_reason
        h[:payer] = payer if payer
        h[:amount] = amount if amount
        h[:extensions] = extensions if extensions
        h
      end

      def encode
        Header.encode(to_h)
      end

      def self.from_h(hash)
        new(
          success: hash["success"],
          transaction: hash["transaction"],
          network: hash["network"],
          payer: hash["payer"],
          error_reason: hash["errorReason"],
          amount: hash["amount"],
          extensions: hash["extensions"]
        )
      end

      def self.decode(encoded_string)
        from_h(Header.decode(encoded_string))
      end
    end
  end
end
