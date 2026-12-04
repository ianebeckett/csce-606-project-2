require "rails_helper"

RSpec.describe CodeFormatter do
  # Ruby
  describe ".format_ruby" do
    it "formats valid Ruby code" do
      result = described_class.format_ruby("x=1")
      expect(result).to eq(code: "x = 1\n", error: nil)
    end

    it "preserves whitespace when the draft is blank" do
      source = "   "
      result = described_class.format_ruby(source)
      expect(result[:code]).to eq(source)
      expect(result[:error]).to match(/enter.*code/i)
    end

    it "preserves invalid Ruby and reports a syntax error" do
      source = "def broken("
      result = described_class.format_ruby(source)
      expect(result[:code]).to eq(source)
      expect(result[:error]).to match(/syntax/i)
    end

    it "preserves a draft that exceeds the size limit" do
      source = "x" * (described_class::MAX_SOURCE_BYTES + 1)
      result = described_class.format_ruby(source)
      expect(result[:code]).to eq(source)
      expect(result[:error]).to match(/too large/i)
    end
  end

  # Python
  describe ".format_python" do
    it "formats a valid Python draft" do
      expect(described_class.format_python("nums=[1,2,3]")).to eq(code: "nums = [1, 2, 3]\n", error: nil)
    end

    it "preserves invalid Python and reports an error" do
      source = "def broken("
      expect(described_class.format_python(source)).to eq(code: source, error:
        "Python formatting failed. Check your syntax and try again.")
    end
  end

  # Go
  describe ".format_go" do
    it "formats a valid Go function" do
      source = "func add(a,b int)int{return a+b}"
      expect(described_class.format_go(source)).to eq(code: "func add(a, b int) int { return a + b }", error: nil)
    end

    it "preserves invalid Go and reports an error" do
      source = "func add("
      expect(described_class.format_go(source)).to eq(code: source, error:
        "Go formatting failed. Check your syntax and try again.")
    end
  end

  # C++
  describe ".format_cpp" do
    it "preserves the original draft and reports an error for invalid C++ syntax" do
      source = "int add(int a,int b){return a+;}"
      result = described_class.format_cpp(source)
      expect(result).to eq(code: source, error: "C++ formatting failed. Check your syntax and try again.")
    end

    it "formats valid C++ code after the syntax check succeeds" do
      source = "int add(int a,int b){return a+b;}"
      result = described_class.format_cpp(source)
      expect(result).to eq(code: "int add(int a, int b) { return a + b; }", error: nil)
    end
  end
end
