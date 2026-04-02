# frozen_string_literal: true

require "spec_helper"

RSpec.describe X402::Types::PaymentRequired do
  let(:attrs) do
    {
      resource: {url: "https://example.com/api", description: "Test API"},
      accepts: [{
        scheme: "exact",
        network: "eip155:84532",
        amount: "10000",
        asset: "0x036CbD53842c5426634e7929541eC2318f3dCF7e",
        pay_to: "0xRecipient",
        max_timeout_seconds: 60,
        extra: {"name" => "USDC", "version" => "2"}
      }]
    }
  end

  it "serializes to a hash with camelCase keys" do
    pr = described_class.new(**attrs)
    h = pr.to_h

    expect(h[:x402Version]).to eq(2)
    expect(h[:resource][:url]).to eq("https://example.com/api")
    expect(h[:accepts].first[:payTo]).to eq("0xRecipient")
    expect(h[:accepts].first[:maxTimeoutSeconds]).to eq(60)
  end

  it "round-trips through encode/decode" do
    pr = described_class.new(**attrs)
    decoded = described_class.decode(pr.encode)

    expect(decoded.x402_version).to eq(2)
    expect(decoded.resource.url).to eq("https://example.com/api")
    expect(decoded.accepts.first.scheme).to eq("exact")
    expect(decoded.accepts.first.pay_to).to eq("0xRecipient")
  end
end
