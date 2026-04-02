# x402.rb

Ruby gem for the [x402 protocol](https://docs.x402.org) — HTTP 402-based on-chain payments for APIs and services.

## Installation

```ruby
gem "x402.rb"
```

## Components

### Facilitator Client

Interact with an x402 facilitator to verify and settle payments:

```ruby
require "x402"

facilitator = X402::Facilitator.new
# or: X402::Facilitator.new(base_url: "https://api.cdp.coinbase.com/platform/v2/x402")

# Check what's supported
facilitator.supported

# Verify a payment
result = facilitator.verify(
  payment_payload: payload,
  payment_requirements: requirements
)
result.valid?      # => true
result.payer       # => "0x..."

# Settle a payment
settlement = facilitator.settle(
  payment_payload: payload,
  payment_requirements: requirements
)
settlement.success?    # => true
settlement.transaction # => "0xabc..."
```

### Server Middleware (Rack)

Gate routes behind x402 payments. Works with Rails, Sinatra, and any Rack app:

```ruby
# config/application.rb (Rails)
config.middleware.use X402::Server::Middleware, routes: {
  "GET /api/premium" => {
    accepts: [{
      scheme: "exact",
      network: "eip155:84532",
      amount: "10000",               # atomic units (USDC has 6 decimals)
      asset: "0x036CbD53842c5426634e7929541eC2318f3dCF7e",
      pay_to: "0xYourWalletAddress",
      max_timeout_seconds: 60,
      extra: { "name" => "USDC", "version" => "2" }
    }],
    description: "Premium market data",
    mime_type: "application/json"
  }
}
```

```ruby
# Sinatra
use X402::Server::Middleware, routes: { ... }
```

The middleware:
1. Returns `402` with a `PAYMENT-REQUIRED` header for gated routes without payment
2. Verifies payment via the facilitator when a `PAYMENT-SIGNATURE` header is present
3. Settles the payment after the downstream app responds successfully
4. Returns the `PAYMENT-RESPONSE` header with settlement details

### Client Middleware (Faraday)

Automatically handle 402 responses by signing and retrying:

```ruby
require "faraday"
require "x402"
require "x402/client/middleware"

conn = Faraday.new("https://api.example.com") do |f|
  f.use X402::Client::Middleware, signer: my_signer
  f.adapter Faraday.default_adapter
end

# Transparently pays for 402-gated resources
response = conn.get("/api/premium")
response.body # => the paid content
```

The `signer` must implement `#sign(payment_required)` and return an `X402::Types::PaymentPayload` (or `nil` to skip payment). This is where you integrate your wallet/key management.

### Configuration

```ruby
X402.configure do |c|
  c.facilitator_url = "https://x402.org/facilitator"  # default (testnet)
  c.x402_version = 2                                   # default
end
```

## Protocol Flow

```
Client                          Server                      Facilitator
  |                               |                             |
  |  GET /premium                 |                             |
  |------------------------------>|                             |
  |                               |                             |
  |  402 + PAYMENT-REQUIRED       |                             |
  |<------------------------------|                             |
  |                               |                             |
  |  GET /premium                 |                             |
  |  + PAYMENT-SIGNATURE          |                             |
  |------------------------------>|                             |
  |                               |  POST /verify               |
  |                               |---------------------------->|
  |                               |  { isValid: true }          |
  |                               |<----------------------------|
  |                               |                             |
  |                               |  POST /settle               |
  |                               |---------------------------->|
  |                               |  { success, transaction }   |
  |                               |<----------------------------|
  |                               |                             |
  |  200 + PAYMENT-RESPONSE       |                             |
  |<------------------------------|                             |
```

## Types

- `X402::Types::PaymentRequired` — server's 402 response with accepted payment options
- `X402::Types::PaymentRequirements` — a single payment option (scheme, network, amount, asset, payTo)
- `X402::Types::PaymentPayload` — client's signed payment authorization
- `X402::Types::SettlementResponse` — settlement result with transaction hash
- `X402::Types::VerifyResponse` — verification result from facilitator
- `X402::Types::ResourceInfo` — URL, description, and MIME type of the resource

All types support `#to_h`, `.from_h(hash)`, `#encode` (Base64 JSON), and `.decode(string)`.

## License

MIT
