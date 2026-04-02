# frozen_string_literal: true

require "spec_helper"

RSpec.describe X402::Server::Middleware do
  include Rack::Test::Methods

  let(:inner_app) do
    lambda { |_env|
      [200, {"content-type" => "application/json"}, ['{"data":"premium"}']]
    }
  end

  let(:routes) do
    {
      "GET /premium" => {
        accepts: [{
          scheme: "exact",
          network: "eip155:84532",
          amount: "10000",
          asset: "0x036CbD53842c5426634e7929541eC2318f3dCF7e",
          pay_to: "0xRecipient",
          max_timeout_seconds: 60,
          extra: {"name" => "USDC", "version" => "2"}
        }],
        description: "Premium content",
        mime_type: "application/json"
      }
    }
  end

  let(:facilitator) { instance_double(X402::Facilitator) }

  let(:app) do
    described_class.new(inner_app, routes: routes, facilitator: facilitator)
  end

  it "passes through non-gated routes" do
    response = get "/free"
    expect(response.status).to eq(200)
  end

  it "returns 402 when no payment header is provided" do
    response = get "/premium"
    expect(response.status).to eq(402)

    payment_required_header = response.headers["PAYMENT-REQUIRED"]
    expect(payment_required_header).not_to be_nil

    decoded = X402::Header.decode(payment_required_header)
    expect(decoded["x402Version"]).to eq(2)
    expect(decoded["accepts"].first["scheme"]).to eq("exact")
  end

  it "returns 200 when valid payment is provided" do
    payment_payload = X402::Types::PaymentPayload.new(
      accepted: {
        scheme: "exact",
        network: "eip155:84532",
        amount: "10000",
        asset: "0x036CbD53842c5426634e7929541eC2318f3dCF7e",
        pay_to: "0xRecipient",
        max_timeout_seconds: 60,
        extra: {"name" => "USDC", "version" => "2"}
      },
      payload: {"signature" => "0xabc", "authorization" => {}}
    )

    allow(facilitator).to receive(:verify).and_return(
      X402::Types::VerifyResponse.new(valid: true, payer: "0xPayer")
    )
    allow(facilitator).to receive(:settle).and_return(
      X402::Types::SettlementResponse.new(
        success: true, transaction: "0xtx", network: "eip155:84532", payer: "0xPayer"
      )
    )

    header "PAYMENT-SIGNATURE", payment_payload.encode
    response = get "/premium"

    expect(response.status).to eq(200)
    expect(response.headers["PAYMENT-RESPONSE"]).not_to be_nil

    settlement = X402::Header.decode(response.headers["PAYMENT-RESPONSE"])
    expect(settlement["success"]).to be true
  end

  it "returns 402 when verification fails" do
    payment_payload = X402::Types::PaymentPayload.new(
      accepted: {
        scheme: "exact",
        network: "eip155:84532",
        amount: "10000",
        asset: "0x036CbD53842c5426634e7929541eC2318f3dCF7e",
        pay_to: "0xRecipient",
        max_timeout_seconds: 60,
        extra: {"name" => "USDC", "version" => "2"}
      },
      payload: {"signature" => "0xbad", "authorization" => {}}
    )

    allow(facilitator).to receive(:verify).and_return(
      X402::Types::VerifyResponse.new(valid: false, invalid_reason: "insufficient_funds")
    )

    header "PAYMENT-SIGNATURE", payment_payload.encode
    response = get "/premium"

    expect(response.status).to eq(402)
  end
end
