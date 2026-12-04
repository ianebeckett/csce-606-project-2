require "rails_helper"

RSpec.describe Judge::Diagnostics do
  let(:code) { "class Solution {\npublic:\n  int f() { return x; }\n};\n" }
  let(:item) { { "line" => 3, "column" => 22, "message" => "'x' was not declared" } }
  let(:valid) { { "kind" => "code", "items" => [ item ] } }

  it "accepts a valid code hash unchanged" do
    expect(described_class.sanitize(valid, code: code)).to eq(valid)
  end

  it "accepts harness and unknown kinds with empty items" do
    %w[harness unknown].each do |kind|
      hash = { "kind" => kind, "items" => [] }
      expect(described_class.sanitize(hash, code: code)).to eq(hash)
    end
  end

  it "returns nil for invalid input" do
    invalid = [
      "nope",
      valid.merge("kind" => "other"),
      valid.merge("items" => Array.new(11, item)),
      valid.merge("items" => [ item.merge("line" => 0) ]),
      valid.merge("items" => [ item.merge("line" => code.lines.count + 1) ]),
      valid.merge("items" => [ item.merge("column" => "3") ]),
      valid.merge("items" => [ item.merge("column" => 0) ]),
      valid.merge("items" => [ item.merge("message" => 5) ]),
      valid.merge("items" => [ item.merge("message" => "a" * 301) ])
    ]
    invalid.each { |raw| expect(described_class.sanitize(raw, code: code)).to be_nil, raw.inspect }
  end

  it "builds the C++ method signature" do
    seed_judge
    expect(described_class.cpp_signature(Problem.find_by!(slug: "contains-duplicate")))
      .to eq("bool containsDuplicate(vector<int>& nums)")
    expect(described_class.cpp_signature(Problem.find_by!(slug: "reverse-linked-list")))
      .to eq("ListNode* reverseList(ListNode* head)")
  end
end
