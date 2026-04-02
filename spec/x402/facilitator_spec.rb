# frozen_string_literal: true

require "spec_helper"

RSpec.describe X402::Facilitator do
  let(:facilitator) { described_class.new(base_url: "https://x402.org/facilitator") }

  let(:payment_requirements) do
    X402::Types::PaymentRequirements.new(
      scheme: "exact",
      network: "eip155:84532",
      amount: "10000",
      asset: "0x036CbD53842c5426634e7929541eC2318f3dCF7e",
      pay_to: "0xRecipient"
    )
  end

  let(:payment_payload) do
    X402::Types::PaymentPayload.new(
      accepted: payment_requirements,
      payload: {"signature" => "0xabc", "authorization" => {}}
    )
  end

  describe "#verify" do
    it "returns a valid VerifyResponse on success" do
      stub_request(:post, "https://x402.org/facilitator/verify")
        .to_return(
          status: 200,
          body: '{"isValid":true,"payer":"0xPayer"}',
          headers: {"Content-Type" => "application/json"}
        )

      result = facilitator.verify(
        payment_payload: payment_payload,
        payment_requirements: payment_requirements
      )

      expect(result).to be_valid
      expect(result.payer).to eq("0xPayer")
    end

    it "returns invalid with reason" do
      stub_request(:post, "https://x402.org/facilitator/verify")
        .to_return(
          status: 200,
          body: '{"isValid":false,"invalidReason":"insufficient_funds"}',
          headers: {"Content-Type" => "application/json"}
        )

      result = facilitator.verify(
        payment_payload: payment_payload,
        payment_requirements: payment_requirements
      )

      expect(result).not_to be_valid
      expect(result.invalid_reason).to eq("insufficient_funds")
    end

    it "raises FacilitatorError on HTTP failure" do
      stub_request(:post, "https://x402.org/facilitator/verify")
        .to_return(status: 500, body: "Internal Server Error")

      expect {
        facilitator.verify(
          payment_payload: payment_payload,
          payment_requirements: payment_requirements
        )
      }.to raise_error(X402::FacilitatorError, /500/)
    end
  end

  describe "#settle" do
    it "returns a successful SettlementResponse" do
      stub_request(:post, "https://x402.org/facilitator/settle")
        .to_return(
          status: 200,
          body: '{"success":true,"transaction":"0xtx","network":"eip155:84532","payer":"0xPayer"}',
          headers: {"Content-Type" => "application/json"}
        )

      result = facilitator.settle(
        payment_payload: payment_payload,
        payment_requirements: payment_requirements
      )

      expect(result).to be_success
      expect(result.transaction).to eq("0xtx")
    end
  end

  describe "#supported" do
    it "returns supported configuration" do
      stub_request(:get, "https://x402.org/facilitator/supported")
        .to_return(
          status: 200,
          body: '{"kinds":[{"x402Version":2,"scheme":"exact","network":"eip155:84532"}]}',
          headers: {"Content-Type" => "application/json"}
        )

      result = facilitator.supported
      expect(result["kinds"].first["scheme"]).to eq("exact")
    end
  end
end
