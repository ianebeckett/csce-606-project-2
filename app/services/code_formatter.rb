require "rbconfig"
require "tempfile"

class CodeFormatter
  MAX_SOURCE_BYTES = 64 * 1024
  TIMEOUT_SECONDS = 4

  # The child runs this fixed script. The learner's draft arrives through stdin
  RUBY_FORMATTER = <<~'RUBY'
    require "syntax_tree"

    source = STDIN.binmode.read.force_encoding("UTF-8")
    begin
      formatted = SyntaxTree.format(source)
      exit 3 if formatted.bytesize > 65_536
      STDOUT.binmode.write(formatted)
    rescue SyntaxTree::Parser::ParseError
      exit 2
    end
  RUBY

  CPP_SYNTAX_CHECK = <<~'PYTHON'
    import sys

    try:
        from tree_sitter import Language, Parser
        import tree_sitter_cpp
    except ImportError:
        sys.exit(4)

    parser = Parser(Language(tree_sitter_cpp.language()))
    tree = parser.parse(sys.stdin.buffer.read())
    sys.exit(2 if tree.root_node.has_error else 0)
  PYTHON

  def self.format_ruby(source, timeout: TIMEOUT_SECONDS)
    command = [ RbConfig.ruby, "-e", RUBY_FORMATTER ]
    format_source(source, command, "Ruby", timeout)
  end

  def self.format_python(source, timeout: TIMEOUT_SECONDS)
    command = [
      ENV.fetch("RUFF_BIN", "ruff"), "format",
      "--isolated", "--target-version", "py315", "-"
    ]
    format_source(source, command, "Python", timeout)
  end

  def self.format_go(source, timeout: TIMEOUT_SECONDS)
    format_source(source, [ "gofmt" ], "Go", timeout)
  end

  def self.format_cpp(source, timeout: TIMEOUT_SECONDS)
    deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + timeout

    python = ENV.fetch("CPP_PARSER_PYTHON", "python3")
    check = format_source(source, [ python, "-P", "-c", CPP_SYNTAX_CHECK ], "C++", timeout)
    return check if check[:error]

    remaining = deadline - Process.clock_gettime(Process::CLOCK_MONOTONIC)
    return { code: source, error: "Formatting timed out. Try again." } if remaining <= 0

    command = [
      ENV.fetch("CLANG_FORMAT_BIN", "clang-format"),
      "--style=LLVM", "--assume-filename=draft.cpp"
    ]
    format_source(source, command, "C++", remaining)
  end

  def self.format_source(source, command, language, timeout)
    if source.bytesize > MAX_SOURCE_BYTES
      return { code: source, error: "Code is too large to format (64 KiB maximum)." }
    end

    if source.strip.empty?
      return { code: source, error: "Enter #{language} code to format." }
    end

    Tempfile.create("format-input") do |input|
      Tempfile.create("format-output") do |output|
        input.binmode
        input.write(source)
        input.rewind
        output.binmode

        pid = Process.spawn(*command, in: input, out: output, err: File::NULL)
        child = Process.detach(pid)

        unless child.join(timeout)
          begin
            Process.kill("KILL", pid)
          rescue Errno::ESRCH
            # The formatter finished just as the timeout expired.
          end
          child.join
          return { code: source, error: "Formatting timed out. Try again." }
        end

        status = child.value

        if status.success?
          output.rewind
          formatted = output.read(MAX_SOURCE_BYTES + 1) || String.new

          if formatted.bytesize > MAX_SOURCE_BYTES
            return { code: source, error: "Formatted code exceeds the 64 KiB limit." }
          end

          return { code: formatted.force_encoding("UTF-8"), error: nil }
        end

        error = if language == "Ruby" && status.exitstatus == 3
                  "Formatted code exceeds the 64 KiB limit."
        elsif language == "Ruby" && status.exitstatus == 2
                  "Check your Ruby syntax and try again."
        elsif language == "C++" && status.exitstatus == 4
                  "The C++ syntax checker is unavailable."
        elsif [ "Python", "Go", "C++" ].include?(language)
                  "#{language} formatting failed. Check your syntax and try again."
        else
                  "The #{language} formatter could not finish."
        end

        { code: source, error: error }
      end
    end
  rescue SystemCallError
    { code: source, error: "The #{language} formatter is unavailable." }
  end

  private_class_method :format_source
end
