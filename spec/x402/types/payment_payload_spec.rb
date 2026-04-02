# frozen_string_literal: true

require "spec_helper"

RSpec.describe X402::Types::PaymentPayload do
  let(:attrs) do
    {
      accepted: {
        scheme: "exact",
        network: "eip155:84532",
        amount: "10000",
        asset: "0x036CbD53842c5426634e7929541eC2318f3dCF7e",
        pay_to: "0xRecipient"
      },
      payload: {
        "signature" => "0xabc123",
        "authorization" => {
          "from" => "0xPayer",
          "to" => "0xRecipient",
          "value" => "10000",
          "validAfter" => "1700000000",
          "validBefore" => "1700000060",
          "nonce" => "0xdef456"
        }
      }
    }
  end

  it "round-trips through encode/decode" do
    pp = described_class.new(**attrs)
    decoded = described_class.decode(pp.encode)

    expect(decoded.accepted.scheme).to eq("exact")
    expect(decoded.payload["signature"]).to eq("0xabc123")
    expect(decoded.payload["authorization"]["from"]).to eq("0xPayer")
  end
end
