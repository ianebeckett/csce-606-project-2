require "rails_helper"

# Opt in with JUDGE_INTEGRATION=1. These compile real programs in fresh containers.
RSpec.describe Judge::DockerRunner, :integration, :docker do
  %w[python go cpp].each do |language|
    context "with #{language}" do
      %w[contains-duplicate reverse-linked-list].each do |slug|
        it "executes #{slug} against every predefined case" do
          problem = Problem.find_by!(slug: slug)
          cases = problem.test_cases.order(:position)
          result = described_class.new.call(
            code: LanguageSolutions::CORRECT.fetch(language).fetch(slug), language: language,
            problem: problem, inputs: cases.map(&:input))

          expect(result.fetch("status")).to eq("ok")
          expect(result.fetch("outputs")).to eq(cases.map(&:expected_output))
          expect(result.fetch("runtime")).to eq(Attempt.language_version(language))
        end
      end

      it "reports a real runtime failure" do
        problem = Problem.find_by!(slug: "contains-duplicate")
        result = described_class.new.call(
          code: LanguageSolutions::RUNTIME_ERROR.fetch(language), language: language,
          problem: problem, inputs: [ problem.test_cases.first.input ])

        expect(result.fetch("status")).to eq("Runtime Error")
        expect(result.fetch("outputs")).to be_empty
      end

      it "reports a real compilation error" do
        problem = Problem.find_by!(slug: "contains-duplicate")
        result = described_class.new.call(
          code: LanguageSolutions::INVALID.fetch(language), language: language,
          problem: problem, inputs: [ problem.test_cases.first.input ])

        expect(result.fetch("status")).to eq("Compilation Error")
        expect(result.fetch("outputs")).to be_empty
      end

      it "terminates a real infinite loop with a timeout" do
        problem = Problem.find_by!(slug: "contains-duplicate")
        result = described_class.new.call(
          code: LanguageSolutions::TIMEOUT.fetch(language), language: language,
          problem: problem, inputs: [ problem.test_cases.first.input ])

        expect(result.fetch("status")).to eq("Timeout")
        expect(result.fetch("outputs")).to be_empty
      end
    end
  end

  context "C++ diagnostics" do
    let(:problem) { Problem.find_by!(slug: "contains-duplicate") }
    let(:secret_input) { { "args" => [ [ 987_654_321, 1 ] ] } }
    let(:correct) { LanguageSolutions::CORRECT.fetch("cpp").fetch("contains-duplicate") }

    def run(code)
      described_class.new.call(code: code, language: "cpp", problem: problem, inputs: [ secret_input ])
    end

    it "reports a learner syntax error at the learner's own line" do
      # g++ reports a missing ';' at the next token, so keep that token on line 4.
      result = run(correct.sub("nums.end());", "nums.end()) int unused = 0;"))

      expect(result.fetch("diagnostics").fetch("kind")).to eq("code")
      expect(result.dig("diagnostics", "items").map { |item| item["line"] }).to eq([ 4 ])
      expect(JSON.generate(result)).not_to include("987654321")
    end

    it "cannot reach the wrapper source through #include" do
      code = "#define int char\n#include \"submission.cpp\"\n#undef int\n#{correct}"
      result = run(code)

      expect(result.fetch("status")).to eq("Compilation Error")
      expect(JSON.generate(result)).not_to include("987654321")
    end

    it "never shows file bytes read with #embed" do
      code = "template<int...> struct T;\nT<\n#embed \"/etc/os-release\"\n> t;\n#{correct}"
      result = run(code)

      expect(result.fetch("status")).to eq("Compilation Error")
      expect(result.fetch("diagnostics")).to eq("kind" => "unknown", "items" => [])
      expect(JSON.generate(result)).not_to match(/\d+, \d+, \d+/)
    end

    it "never shows file bytes read through a NUL line splice" do
      code = "template<int...> struct T;\nT<\n%\\\0\n:embed \"/etc/os-release\"\n> t;\n#{correct}"
      result = run(code)

      expect(result.fetch("status")).to eq("Compilation Error")
      expect(result.fetch("diagnostics")).to eq("kind" => "unknown", "items" => [])
      expect(JSON.generate(result)).not_to match(/\d+, \d+, \d+/)
    end

    it "reports a harness mismatch for a misspelled method name" do
      result = run(correct.sub("containsDuplicate", "containsDuplicat"))

      expect(result.fetch("diagnostics")).to eq("kind" => "harness", "items" => [])
      expect(JSON.generate(result)).not_to include("987654321")
    end
  end
end
