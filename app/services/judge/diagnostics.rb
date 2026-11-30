module Judge
  # The single gate for compiler diagnostics reported by the judge. Rails does
  # not trust the judge's payload: anything malformed is dropped (nil).
  module Diagnostics
    MAX_ITEMS = 10
    MAX_MESSAGE = 300
    KINDS = %w[code harness unknown].freeze

    class << self
      def sanitize(raw, code:)
        return unless raw.is_a?(Hash) && KINDS.include?(raw["kind"])

        items = raw["items"]
        return unless items.is_a?(Array) && items.length <= MAX_ITEMS

        line_count = code.to_s.lines.count
        clean = items.map { |item| sanitize_item(item, line_count) }
        return if clean.any?(&:nil?)

        { "kind" => raw["kind"], "items" => clean }
      end

      # The method line of the C++ starter code, without its opening brace.
      def cpp_signature(problem)
        line = Language.starter_code(problem, "cpp").lines.find { |l| l.match?(/\)\s*\{\s*\z/) }
        line&.strip&.delete_suffix("{")&.strip
      end

      private

      def sanitize_item(item, line_count)
        return unless item.is_a?(Hash)

        line = item["line"]
        column = item["column"]
        message = item["message"]
        return unless line.is_a?(Integer) && line.between?(1, line_count)
        return unless column.is_a?(Integer) && column >= 1
        return unless message.is_a?(String) && message.length <= MAX_MESSAGE

        { "line" => line, "column" => column, "message" => message }
      end
    end
  end
end
