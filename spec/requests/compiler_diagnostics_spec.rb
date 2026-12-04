require "rails_helper"

RSpec.describe "C++ compiler errors on the result page", type: :request do
  include JudgeHelpers

  CPP_CODE = "class Solution {\npublic:\n  bool f(int x) { return x << 1; }\n  int g;\n};\n".freeze

  before { seed_judge }

  let(:learner) { create_user }

  def cpp_attempt(user: learner, diagnostics:, error_message: "Your code does not compile.")
    problem = Problem.find_by!(slug: "contains-duplicate")
    user.practice_sessions.create!(problem: problem, started_at: Time.current).attempts.create!(
      code: CPP_CODE, language: "cpp", judge_result: "Compilation Error", passed_cases: 0, total_cases: 6,
      error_message: error_message, compiler_diagnostics: diagnostics)
  end

  def item(line, column, message) = { "line" => line, "column" => column, "message" => message }

  def page_for(attempt)
    sign_in(attempt.practice_session.user)
    get attempt_path(attempt)
    Nokogiri::HTML(response.body)
  end

  it "shows each error under its line, in order, and counts them" do
    attempt = cpp_attempt(diagnostics: { "kind" => "code", "items" => [
      item(2, 5, "first"), item(2, 9, "second"), item(4, 3, "third") ] })

    page = page_for(attempt)

    expect(page.css("ol.review-code li")[1].css(".compiler-error").map { _1.text.squish })
      .to eq([ "Line 2, column 5: first", "Line 2, column 9: second" ])
    expect(page.css("ol.review-code li")[3].css(".compiler-error").size).to eq(1)
    expect(page.at_css(".result-card").text).to include("3 errors")
    expect(page.at_css("pre.saved-code")).to be_nil
  end

  it "escapes compiler messages" do
    attempt = cpp_attempt(diagnostics: { "kind" => "code", "items" => [
      item(3, 1, "no match for 'operator<<' (operand types are std::vector<int>)") ] })

    page_for(attempt)

    expect(response.body).to include("&lt;&lt;").and include("vector&lt;int&gt;")
    expect(response.body).not_to include("<int>")
  end

  it "says when the list was capped at ten" do
    items = (1..10).map { item(1, _1, "e#{_1}") }

    page = page_for(cpp_attempt(diagnostics: { "kind" => "code", "items" => items }))

    expect(page.at_css(".result-card").text).to include("Showing the first 10 errors.")
  end

  it "keeps the plain code and shows the hint for harness problems" do
    hint = "Your code compiles, but the judge could not call it."
    attempt = cpp_attempt(error_message: hint, diagnostics: { "kind" => "harness", "items" => [ item(1, 1, "x") ] })

    page = page_for(attempt)

    expect(page.at_css("ol.review-code")).to be_nil
    expect(page.at_css("pre.saved-code")).to be_present
    expect(page.at_css("pre.error-detail").text).to include(hint)
  end

  it "leaves older attempts without diagnostics unchanged" do
    page = page_for(cpp_attempt(diagnostics: nil))

    expect(page.at_css("pre.saved-code")).to be_present
    expect(page.at_css("ol.review-code")).to be_nil
    expect(page.at_css("pre.error-detail").text).to include("Your code does not compile.")
  end

  it "does not show another learner's attempt" do
    attempt = cpp_attempt(diagnostics: nil)
    sign_in(create_user(email: "other@example.com"))

    get attempt_path(attempt)

    expect(response).to have_http_status(:not_found)
  end
end
