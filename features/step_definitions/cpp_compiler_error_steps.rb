CPP_CORRECT_SOLUTION = LanguageSolutions::CORRECT.fetch("cpp").fetch("contains-duplicate")

def submit_cpp_code(code)
  @problem = Problem.find_by!(slug: "contains-duplicate")
  @submitted_code = code
  visit problem_path(@problem, language: "cpp")
  fill_in "C++ source code", with: code
  click_button "Submit C++ solution"
  @attempt = Attempt.order(:id).last
end

When("I submit C++ code missing a semicolon on line 4") do
  # g++ reports a missing ';' at the next token, so keep that token on line 4.
  code = CPP_CORRECT_SOLUTION.sub("nums.end());", "nums.end()) int unused = 0;")
  unless ENV["JUDGE_INTEGRATION"] == "1"
    line = Submission::CPP_HEADER.lines.count + 4
    use_scripted_executor(
      compilation: executor_result(stderr: "private compiler output", exit_status: 1),
      diagnostic_check: lambda do |learner|
        executor_result(stderr: "#{learner}:#{line}:5: error: expected ';' before 'return'\n", exit_status: 1)
      end)
  end
  submit_cpp_code(code)
end

Then("I see the compiler error under line 4 of my code") do
  expect(page).to have_content("1 error")
  expect(page).to have_content("Your code could not be compiled. See the errors under your code.")
  line = page.all("ol.review-code > li")[3]
  expect(line).to have_css(".compiler-error", count: 1)
  expect(line.find(".compiler-error").text).to match(/\ALine 4, column \d+: .+/)
  expect(page.all(".compiler-error").size).to eq(1)
end

When("I resubmit the corrected C++ code") do
  unless ENV["JUDGE_INTEGRATION"] == "1"
    use_scripted_executor do |problem|
      problem.test_cases.order(:position).map { |test_case| executor_result(stdout: JSON.generate(test_case.expected_output)) }
    end
  end
  submit_cpp_code(CPP_CORRECT_SOLUTION)
  perform_enqueued_jobs
  click_link "Refresh result"
end

Then("no compiler errors are shown") do
  expect(page).not_to have_css(".compiler-error")
  expect(page).not_to have_content("could not be compiled")
end

When("I submit C++ code with a misspelled method name") do
  code = CPP_CORRECT_SOLUTION.sub("containsDuplicate", "containsDuplicates")
  unless ENV["JUDGE_INTEGRATION"] == "1"
    use_scripted_executor(
      compilation: executor_result(stderr: "private compiler output", exit_status: 1),
      diagnostic_check: executor_result(exit_status: 0))
  end
  submit_cpp_code(code)
end

Then("I am told the Solution class needs {string}") do |signature|
  expect(page).to have_content("Your code compiles, but the judge could not call it.")
  expect(page).to have_content("Your Solution class needs: #{signature}")
  expect(page).not_to have_css(".compiler-error")
end

Then("no hidden test input appears on the page") do
  @problem.test_cases.where(visible: false).each do |test_case|
    expect(page.text).not_to include(JSON.generate(test_case.input["args"].first))
  end
end

Given("the judge returns an unreadable C++ error list") do
  runner = instance_double(Judge::DockerRunner)
  allow(Judge::Runner).to receive(:build).and_return(runner)
  allow(runner).to receive(:call).and_return(
    "status" => "Compilation Error", "outputs" => [], "runtime" => "C++23 (GCC 16.2.0)",
    "diagnostics" => { "kind" => "code", "items" => [ { "line" => 999, "column" => 1, "message" => "x" } ] })
end

Then("no compiler errors are listed under my code") do
  expect(page).not_to have_css(".compiler-error")
  expect(page).not_to have_css("ol.review-code")
  expect(page).not_to have_content("See the errors under your code")
end
