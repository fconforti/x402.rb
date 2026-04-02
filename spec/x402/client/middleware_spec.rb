# frozen_string_literal: true

require "spec_helper"

RSpec.describe X402::Client::Middleware do
  let(:payment_required) do
    X402::Types::PaymentRequired.new(
      resource: {url: "https://api.example.com/data"},
      accepts: [{
        scheme: "exact",
        network: "eip155:84532",
        amount: "10000",
        asset: "0x036CbD53842c5426634e7929541eC2318f3dCF7e",
        pay_to: "0xRecipient"
      }]
    )
  end

  let(:payment_payload) do
    X402::Types::PaymentPayload.new(
      accepted: payment_required.accepts.first,
      payload: {"signature" => "0xsigned", "authorization" => {}}
    )
  end

  let(:signer) { double("Signer") }

  let(:conn) do
    Faraday.new do |f|
      f.use described_class, signer: signer
      f.adapter :test do |stub|
        call_count = 0
        stub.get("/data") do |env|
          call_count += 1
          if call_count == 1
            [402, {"PAYMENT-REQUIRED" => payment_required.encode}, ""]
          else
            [200, {}, '{"result":"ok"}']
          end
        end
        stub.get("/free") do
          [200, {}, '{"free":"data"}']
        end
      end
    end
  end

  it "passes through non-402 responses" do
    expect(signer).not_to receive(:sign)
    response = conn.get("/free")
    expect(response.status).to eq(200)
  end

  it "handles 402 by signing and retrying" do
    expect(signer).to receive(:sign)
      .with(an_instance_of(X402::Types::PaymentRequired))
      .and_return(payment_payload)

    response = conn.get("/data")
    expect(response.status).to eq(200)
    expect(response.body).to eq('{"result":"ok"}')
  end

  it "returns 402 if signer returns nil" do
    expect(signer).to receive(:sign).and_return(nil)

    response = conn.get("/data")
    expect(response.status).to eq(402)
  end
end
