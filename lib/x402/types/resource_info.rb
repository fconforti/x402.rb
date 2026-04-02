# frozen_string_literal: true

module X402
  module Types
    class ResourceInfo
      attr_accessor :url, :description, :mime_type

      def initialize(url:, description: nil, mime_type: nil)
        @url = url
        @description = description
        @mime_type = mime_type
      end

      def to_h
        h = {url: url}
        h[:description] = description if description
        h[:mimeType] = mime_type if mime_type
        h
      end

      def self.from_h(hash)
        return nil if hash.nil?

        new(
          url: hash["url"],
          description: hash["description"],
          mime_type: hash["mimeType"]
        )
      end
    end
  end
end
