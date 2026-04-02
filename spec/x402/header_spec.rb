# frozen_string_literal: true

require "spec_helper"

RSpec.describe X402::Header do
  describe ".encode / .decode" do
    it "round-trips a hash through Base64 JSON" do
      data = {"foo" => "bar", "num" => 42}
      encoded = described_class.encode(data)
      decoded = described_class.decode(encoded)

      expect(decoded).to eq(data)
    end

    it "encodes a raw JSON string" do
      json = '{"key":"value"}'
      encoded = described_class.encode(json)
      decoded = described_class.decode(encoded)

      expect(decoded).to eq({"key" => "value"})
    end

    it "raises DecodeError on invalid Base64" do
      expect { described_class.decode("!!!") }.to raise_error(X402::DecodeError)
    end

    it "raises DecodeError on invalid JSON" do
      encoded = Base64.strict_encode64("not json")
      expect { described_class.decode(encoded) }.to raise_error(X402::DecodeError)
    end
  end
end
