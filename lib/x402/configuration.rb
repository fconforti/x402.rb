# frozen_string_literal: true

module X402
  class Configuration
    attr_accessor :facilitator_url, :x402_version

    TESTNET_FACILITATOR = "https://x402.org/facilitator"
    PRODUCTION_FACILITATOR = "https://api.cdp.coinbase.com/platform/v2/x402"

    def initialize
      @facilitator_url = TESTNET_FACILITATOR
      @x402_version = 2
    end
  end

  class << self
    def configuration
      @configuration ||= Configuration.new
    end

    def configure
      yield(configuration)
    end

    def reset_configuration!
      @configuration = Configuration.new
    end
  end
end
