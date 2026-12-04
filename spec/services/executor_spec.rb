require "rails_helper"
require_relative "../../judge/runner"

# Exercise the actual executor without compiling programs or waiting on clocks.
# Integration specs retain real language execution; Docker specs check isolation.
RSpec.describe Submission do
  let(:command) { instance_double(Command) }
  let(:executor) { described_class.new(command: command) }
  let(:success) { Command::Result.new("true", "", 0, false, false) }
  let(:payload) do
    problem = Problem.find_by!(slug: "contains-duplicate")
    Judge::Payload.build(code: RubySolutions::CORRECT.fetch(problem.slug), language: "ruby", problem: problem,
      inputs: [ { "args" => [ [ 1, 1 ] ] }, { "args" => [ [ 2, 2 ] ] }, { "args" => [ [ 3, 3 ] ] } ]).deep_stringify_keys
  end

  %w[ruby python go cpp].each do |language|
    context "with #{language}" do
      let(:payload) do
        problem = Problem.find_by!(slug: "contains-duplicate")
        code = language == "ruby" ? RubySolutions::CORRECT.fetch(problem.slug) : LanguageSolutions::CORRECT.fetch(language).fetch(problem.slug)
        Judge::Payload.build(code: code, language: language, problem: problem,
          inputs: [ { "args" => [ [ 1, 1 ] ] }, { "args" => [ [ 2, 2 ] ] }, { "args" => [ [ 3, 3 ] ] } ]).deep_stringify_keys
      end

      it "parses outputs in case order and removes temporary files" do
        directory = nil
        expect(command).to receive(:call).with(anything, timeout: 15).ordered do |arguments, timeout:|
          directory = File.dirname(arguments.last)
          expect(File.file?(arguments.last)).to be(true)
          success
        end
        [ true, false, true ].each_with_index do |output, index|
          expect(command).to receive(:call).with(anything, timeout: 4).ordered do |arguments, timeout:|
            expect(arguments.last).to eq(index.to_s)
            Command::Result.new(JSON.generate(output), "", 0, false, false)
          end
        end

        expect(executor.call(payload)).to eq("status" => "ok", "outputs" => [ true, false, true ])
        expect(File.exist?(directory)).to be(false)
      end

      it "generates linked-list input and output adapters" do
        linked = Problem.find_by!(slug: "reverse-linked-list")
        code = language == "ruby" ? RubySolutions::CORRECT.fetch(linked.slug) : LanguageSolutions::CORRECT.fetch(language).fetch(linked.slug)
        linked_payload = Judge::Payload.build(code: code, language: language, problem: linked,
          inputs: [ { "args" => [ [ 1, 2 ] ] } ]).deep_stringify_keys
        expect(command).to receive(:call).with(anything, timeout: 15).ordered do |arguments, timeout:|
          directory = File.dirname(arguments.last)
          wrapper = case language
          when "ruby" then File.join(directory, "wrapper.rb")
          when "python" then File.join(directory, "wrapper.py")
          else arguments.last
          end
          source = File.read(wrapper)
          expect(source).to include("ListNode")
          case language
          when "ruby"
            expect(source).to include("build_list(arguments[0]) if true", "list_values(output) if true")
          when "python"
            expect(source).to include("if True:\n    arguments[0] = build_list(arguments[0])", "output = list_values(output)")
          when "go"
            expect(source).to include("reverseList(buildList([]int{1, 2}))", "Encode(listValues(result))")
          when "cpp"
            expect(source).to include("ListNode* argument0 = buildList(std::vector<int>{1, 2});",
              "bool writeOutput(ListNode* node)", "writeOutput(output)")
          end
          success
        end
        expect(command).to receive(:call).with(anything, timeout: 4).ordered
          .and_return(Command::Result.new("[2,1]", "", 0, false, false))

        expect(executor.call(linked_payload)).to eq("status" => "ok", "outputs" => [ [ 2, 1 ] ])
      end

      it "stops after a compilation failure without running any cases" do
        expect(command).to receive(:call).with(anything, timeout: 15).ordered
          .and_return(Command::Result.new("", "syntax error", 1, false, false))
        expected = { "status" => "Compilation Error", "outputs" => [] }
        if language == "cpp"
          expect(command).to receive(:call).with(anything, timeout: 5).ordered
            .and_return(Command::Result.new("", "garbage", 1, false, false))
          expected["diagnostics"] = { "kind" => "unknown", "items" => [] }
        end

        expect(executor.call(payload)).to eq(expected)
      end

      it "reports a timeout while preserving earlier outputs and skipping later cases" do
        payload["code"] = language == "ruby" ? "def contains_duplicate(nums); loop {}; end" : LanguageSolutions::TIMEOUT.fetch(language)
        expect(command).to receive(:call).with(anything, timeout: 15).ordered.and_return(success)
        expect(command).to receive(:call).with(anything, timeout: 4).ordered.and_return(success)
        expect(command).to receive(:call).with(anything, timeout: 4).ordered
          .and_return(Command::Result.new("", "", nil, true, false))

        expect(executor.call(payload)).to eq("status" => "Timeout", "outputs" => [ true ])
      end

      it "reports a runtime failure while preserving earlier outputs and skipping later cases" do
        expect(command).to receive(:call).with(anything, timeout: 15).ordered.and_return(success)
        expect(command).to receive(:call).with(anything, timeout: 4).ordered.and_return(success)
        expect(command).to receive(:call).with(anything, timeout: 4).ordered
          .and_return(Command::Result.new("", "private stack trace", 1, false, false))

        expect(executor.call(payload)).to eq("status" => "Runtime Error", "outputs" => [ true ])
      end
    end
  end

  it "preserves earlier outputs and stops when a case emits malformed JSON" do
    expect(command).to receive(:call).with(anything, timeout: 15).ordered.and_return(success)
    expect(command).to receive(:call).with(anything, timeout: 4).ordered.and_return(success)
    expect(command).to receive(:call).with(anything, timeout: 4).ordered
      .and_return(Command::Result.new("not json", "", 0, false, false))

    expect(executor.call(payload)).to eq("status" => "Runtime Error", "outputs" => [ true ])
  end

  it "rejects truncated output even when the process exits successfully" do
    expect(command).to receive(:call).with(anything, timeout: 15).ordered.and_return(success)
    expect(command).to receive(:call).with(anything, timeout: 4).ordered
      .and_return(Command::Result.new("true", "", 0, false, true))

    expect(executor.call(payload)).to eq("status" => "Runtime Error", "outputs" => [])
  end

  it "rejects an unsupported executor language before invoking a command" do
    payload["language"] = "javascript"
    expect(command).not_to receive(:call)

    expect(executor.call(payload)).to eq("status" => "Runtime Error", "outputs" => [])
  end

  it "rejects an incomplete payload before invoking a command" do
    payload.delete("method_name")
    expect(command).not_to receive(:call)

    expect(executor.call(payload)).to eq("status" => "Runtime Error", "outputs" => [])
  end

  %w[go cpp].each do |language|
    it "encodes string, scalar, and array arguments for #{language}" do
      text = "quoted \"text\"\nnext"
      code = if language == "go"
        "func checkValues(text string, count int, nums []int) bool { return true }"
      else
        "class Solution { public: bool checkValues(string text, int count, vector<int> nums) { return true; } };"
      end
      payload.merge!("language" => language, "method_name" => "check_values", "code" => code,
        "inputs" => [ { "args" => [ text, 3, [ 1, 2 ] ] } ])
      expect(command).to receive(:call).with(anything, timeout: 15).ordered do |arguments, timeout:|
        source = File.read(arguments.last)
        if language == "go"
          expect(source).to include("checkValues(#{JSON.generate(text)}, 3, []int{1, 2})")
        else
          expect(source).to include("std::string argument0 = #{JSON.generate(text)};", "int argument1 = 3;",
            "std::vector<int> argument2 = std::vector<int>{1, 2};", "checkValues(argument0, argument1, argument2)")
        end
        success
      end
      expect(command).to receive(:call).with(anything, timeout: 4).ordered.and_return(success)

      expect(executor.call(payload)).to eq("status" => "ok", "outputs" => [ true ])
    end
  end

  context "C++ diagnostics" do
    let(:payload) do
      problem = Problem.find_by!(slug: "contains-duplicate")
      Judge::Payload.build(code: LanguageSolutions::INVALID.fetch("cpp"), language: "cpp", problem: problem,
        inputs: [ { "args" => [ [ 1, 1 ] ] } ]).deep_stringify_keys
    end
    let(:failed) { Command::Result.new("", "full wrapper error", 1, false, false) }
    let(:header_lines) { Submission::CPP_HEADER.lines.count }
    let(:long_message) { "m" * 400 }

    def check(stderr, status: 1, timed_out: false) = Command::Result.new("", stderr, status, timed_out, false)

    def diagnose_with(code: nil, &stderr_for)
      payload["code"] = code if code
      expect(command).to receive(:call).with(anything, timeout: 15).ordered.and_return(failed)
      expect(command).to receive(:call).with(anything, timeout: 5).ordered do |arguments, timeout:|
        check(stderr_for.call(arguments.last))
      end
      executor.call(payload)
    end

    it "maps learner-file errors to the learner's own lines" do
      payload["code"] = "class Solution {\n  int a;\n  for (;;) {}\n};\n"
      expect(command).to receive(:call).with(anything, timeout: 15).ordered.and_return(failed)
      expect(command).to receive(:call).with(anything, timeout: 5).ordered do |arguments, timeout:|
        expect(arguments).to include("-fsyntax-only", "-fdiagnostics-plain-output")
        learner = File.read(arguments.last)
        expect(learner).to eq(Submission::CPP_HEADER + payload.fetch("code"))
        expect(learner).not_to include("main(")
        check("#{arguments.last}:12:5: error: expected ';' before 'for'\n" \
              "#{arguments.last}:12:5: note: some note\n")
      end

      expect(executor.call(payload)).to eq(
        "status" => "Compilation Error", "outputs" => [],
        "diagnostics" => { "kind" => "code", "items" => [
          { "line" => 12 - header_lines, "column" => 5, "message" => "expected ';' before 'for'" } ] })
    end

    it "attributes standard-library errors to the learner's required-from-here line" do
      result = diagnose_with(code: "a\nb\nc\nd\ne\nf\ng\n") do |path|
        "#{path}:#{header_lines + 5}:14:   required from here\n" \
          "/usr/local/include/c++/16.2.0/bits/stl_algo.h:1914:50: error: no match for 'operator-'\n"
      end

      expect(result.dig("diagnostics", "items")).to eq(
        [ { "line" => 5, "column" => 14, "message" => "no match for 'operator-'" } ])
    end

    it "drops errors from non-system files even after a required-from-here line" do
      result = diagnose_with(code: "a\nb\n") do |path|
        "#{path}:#{header_lines + 1}:14:   required from here\n" \
          "/tmp/codecoach-x/submission.cpp:40:9: error: narrowing 987654321 to 'char'\n"
      end

      expect(result.fetch("diagnostics")).to eq("kind" => "unknown", "items" => [])
      expect(JSON.generate(result)).not_to include("987654321")
    end

    it "does not reuse a stale required-from-here location after a learner error" do
      result = diagnose_with(code: "a\nb\n") do |path|
        "#{path}:#{header_lines + 1}:14:   required from here\n" \
          "#{path}:#{header_lines + 2}:1: error: first\n" \
          "/usr/local/include/c++/16.2.0/bits/x.h:1:1: error: stale\n"
      end

      expect(result.dig("diagnostics", "items").map { |item| item["message"] }).to eq([ "first" ])
    end

    it "checks the learner file in a different directory from the wrapper" do
      compile_file = check_file = nil
      expect(command).to receive(:call).with(anything, timeout: 15).ordered do |arguments, timeout:|
        compile_file = arguments.last
        failed
      end
      expect(command).to receive(:call).with(anything, timeout: 5).ordered do |arguments, timeout:|
        check_file = arguments.last
        check("", status: 0)
      end
      executor.call(payload)

      expect(File.dirname(check_file)).not_to eq(File.dirname(compile_file))
    end

    it "drops library errors with no learner location and never keeps paths" do
      result = diagnose_with do |_path|
        "/usr/local/include/c++/16.2.0/bits/stl_algo.h:1914:50: error: no match for 'operator-'\n"
      end

      expect(result.fetch("diagnostics")).to eq("kind" => "unknown", "items" => [])
      expect(JSON.generate(result)).not_to include("/usr/local", "/tmp")
    end

    it "clamps end of input to the last line" do
      result = diagnose_with(code: "class A {\n  int x;\n  int y;\n  int z;\n") do |path|
        "#{path}:#{header_lines + 5}:1: error: expected '}' at end of input\n"
      end

      expect(result.dig("diagnostics", "items").map { |item| item["line"] }).to eq([ 4 ])
    end

    it "drops lines inside the header or beyond end of input + 1" do
      result = diagnose_with(code: "a\nb\n") do |path|
        "#{path}:3:1: error: in header\n#{path}:#{header_lines + 4}:1: error: far beyond\n" \
          "#{path}:#{header_lines + 2}:1: error: valid\n"
      end

      expect(result.dig("diagnostics", "items")).to eq([ { "line" => 2, "column" => 1, "message" => "valid" } ])
    end

    it "removes duplicates, caps at 10 items, and trims messages to 300 characters" do
      result = diagnose_with(code: "a\n" * 20) do |path|
        lines = (1..12).map { |number| "#{path}:#{header_lines + number}:1: error: problem #{number}\n" }
        lines.insert(3, lines.first)
        lines << "#{path}:#{header_lines + 1}:2: error: #{long_message}\n"
        lines.join
      end
      items = result.dig("diagnostics", "items")

      expect(items.size).to eq(10)
      expect(items.uniq.size).to eq(10)

      long = diagnose_with(code: "a\n") { |path| "#{path}:#{header_lines + 1}:2: error: #{long_message}\n" }
      expect(long.dig("diagnostics", "items").first.fetch("message").length).to eq(300)
    end

    it "counts CRLF code lines like LF" do
      result = diagnose_with(code: "class Solution {\r\npublic:\r\n  bool f() { return x; }\r\n};\r\n") do |path|
        "#{path}:#{header_lines + 3}:3: error: 'x' was not declared in this scope\n"
      end

      expect(result.dig("diagnostics", "items").first.fetch("line")).to eq(3)
    end

    it "reports a harness mismatch when the learner-only check compiles" do
      expect(command).to receive(:call).with(anything, timeout: 15).ordered.and_return(failed)
      expect(command).to receive(:call).with(anything, timeout: 5).ordered.and_return(check("", status: 0))

      expect(executor.call(payload).fetch("diagnostics")).to eq("kind" => "harness", "items" => [])
    end

    it "reports unknown when the check times out or the output has no errors" do
      [ check("", status: nil, timed_out: true), check("garbage") ].each do |outcome|
        expect(command).to receive(:call).with(anything, timeout: 15).ordered.and_return(failed)
        expect(command).to receive(:call).with(anything, timeout: 5).ordered.and_return(outcome)

        expect(executor.call(payload).fetch("diagnostics")).to eq("kind" => "unknown", "items" => [])
      end
    end

    {
      "#embed" => "template<int...> struct T;\nT<\n#embed \"/tmp/marker.txt\"\n> t;\n",
      "%:embed" => "%:embed \"/tmp/marker.txt\"\n",
      "#/**/embed" => "#/**/embed \"/tmp/marker.txt\"\n",
      "#line" => "#line 1 \"x/learner.cpp\"\nint x = ;\n",
      "a quoted #include" => "#include \"x\"\n",
      "an absolute #include" => "#include </etc/passwd>\n",
      "a parent-directory #include" => "#include <../x>\n",
      "#include_next" => "#include_next <vector>\n",
      "#pragma" => "#pragma once\n",
      "a backslash-spliced directive" => "#inc\\\nlude <x>\n",
      "a backslash splice in a define" => "#define X \\\nY\n",
      "a CRLF backslash splice" => "#define X \\\r\nY\n",
      "a backslash-space splice" => "#emb\\ \ned \"/tmp/marker.txt\"\n",
      "a lone-CR line break" => "int y;\r#embed \"/tmp/marker.txt\"\r",
      "a # inside a string" => "const char* s = \"a#b\";\n",
      "__has_include" => "#if __has_include(<vector>)\n#endif\n",
      "__has_embed" => "#if __has_embed(\"x\")\n#endif\n",
      "_Pragma" => "_Pragma(\"once\")\n",
      "a universal character name" => "_\\u0050ragma(\"once\")\n",
      "a stringizing define" => "#define S(x) #x\n",
      "a NUL splice" => "template<int...> struct T;\nT<\n%\\\0\n:embed \"/etc/os-release\"\n> t;\n",
      "a lone NUL" => "int x = \0;\n",
      "a control character" => "int x = \x01;\n",
      "a non-standard header" => "#include <ft2build.h>\n",
      "a non-standard header path" => "#include <freetype2/freetype/ftlogging.h>\n"
    }.each do |label, code|
      it "skips the check for code using #{label}" do
        payload["code"] = code
        expect(command).to receive(:call).once.with(anything, timeout: 15).and_return(failed)

        expect(executor.call(payload)).to eq(
          "status" => "Compilation Error", "outputs" => [], "diagnostics" => { "kind" => "unknown", "items" => [] })
      end
    end

    it "still checks code that only uses allowed preprocessor lines" do
      code = "#include <vector>\n  # define ll long long\n#ifndef X\n#endif\r\n#include <bits/stdc++.h>\n#include <cstdint>\nclass Solution {"
      result = diagnose_with(code: code) { |path| "#{path}:#{header_lines + 7}:1: error: expected '}'\n" }

      expect(result.dig("diagnostics", "items")).to eq([ { "line" => 7, "column" => 1, "message" => "expected '}'" } ])
    end

    it "skips the check when the normal compile timed out" do
      expect(command).to receive(:call).once.with(anything, timeout: 15)
        .and_return(Command::Result.new("", "", nil, true, false))

      expect(executor.call(payload)).to eq(
        "status" => "Compilation Error", "outputs" => [], "diagnostics" => { "kind" => "unknown", "items" => [] })
    end

    it "keeps the Compilation Error when the check itself cannot run" do
      expect(command).to receive(:call).with(anything, timeout: 15).ordered.and_return(failed)
      expect(command).to receive(:call).with(anything, timeout: 5).ordered.and_raise(Errno::ENOENT)

      expect(executor.call(payload)).to eq(
        "status" => "Compilation Error", "outputs" => [], "diagnostics" => { "kind" => "unknown", "items" => [] })
    end

    it "drops errors from files that only look like system headers" do
      result = diagnose_with(code: "a\nb\n") do |path|
        "#{path}:#{header_lines + 1}:14:   required from here\n" \
          "/usr/../tmp/x.txt:1:1: error: SECRET does not name a type\n"
      end

      expect(result.fetch("diagnostics")).to eq("kind" => "unknown", "items" => [])
      expect(JSON.generate(result)).not_to include("SECRET")
    end

    it "removes the check's own directory from messages" do
      result = diagnose_with(code: "a\n") do |path|
        "#{path}:#{header_lines + 1}:1: error: '#{File.dirname(path)}/learner.cpp' is bad\n"
      end

      expect(result.dig("diagnostics", "items").first.fetch("message")).to eq("'learner.cpp' is bad")
    end

    it "leaves other languages without diagnostics" do
      payload.merge!("language" => "ruby", "code" => "def x(")
      expect(command).to receive(:call).once.with(anything, timeout: 15).and_return(failed)

      expect(executor.call(payload)).to eq("status" => "Compilation Error", "outputs" => [])
    end
  end
end
