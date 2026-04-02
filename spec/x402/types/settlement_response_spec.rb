# frozen_string_literal: true

require "spec_helper"

RSpec.describe X402::Types::SettlementResponse do
  it "reports success" do
    sr = described_class.new(
      success: true,
      transaction: "0xabc",
      network: "eip155:84532",
      payer: "0xPayer"
    )

    expect(sr).to be_success
    expect(sr.transaction).to eq("0xabc")
  end

  it "reports failure with reason" do
    sr = described_class.new(
      success: false,
      transaction: "",
      network: "eip155:84532",
      error_reason: "insufficient_funds"
    )

    expect(sr).not_to be_success
    expect(sr.error_reason).to eq("insufficient_funds")
  end

  it "round-trips through encode/decode" do
    sr = described_class.new(
      success: true,
      transaction: "0xabc",
      network: "eip155:84532",
      payer: "0xPayer"
    )
    decoded = described_class.decode(sr.encode)

    expect(decoded).to be_success
    expect(decoded.transaction).to eq("0xabc")
    expect(decoded.payer).to eq("0xPayer")
  end
end
