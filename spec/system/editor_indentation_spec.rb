require "rails_helper"
require "capybara/cuprite"

RSpec.describe "Editor indentation", :integration, :docker, type: :system do
  include ActiveJob::TestHelper

  let(:problem) { Problem.find_by!(slug: "contains-duplicate") }

  before { driven_by(:cuprite, options: { process_timeout: 30 }) }

  def sign_in_through_form(user)
    visit new_session_path
    fill_in "Email", with: user.email
    fill_in "Password", with: "correct-horse-battery"
    click_button "Sign in"
    expect(page).to have_current_path(problems_path)
  end

  it "keeps the indentation in the Python source that reaches the judge" do
    user = create_user
    sign_in_through_form(user)
    visit problem_path(problem, language: "python")

    signature = "class Solution:\n    def containsDuplicate(self, nums):"
    body = "return len(set(nums)) != len(nums)"
    solution = "#{signature}\n        #{body}"
    editor = find_field("Python source code")
    editor.set(signature)
    editor.send_keys(:enter, :tab, body)
    expect(editor.value).to eq(solution)
    editor.send_keys([ :control, :enter ])

    expect(page).to have_content("Pending")
    attempt = user.attempts.sole
    expect(attempt.code.gsub("\r\n", "\n")).to eq(solution)
    expect(attempt.language).to eq("python")
    expect(JudgeSubmissionJob).to have_been_enqueued.with(attempt)

    perform_enqueued_jobs(only: JudgeSubmissionJob)
    visit attempt_path(attempt)
    expect(page).to have_content("Accepted")
    expect(attempt.reload).to have_attributes(passed_cases: problem.test_cases.count, total_cases: problem.test_cases.count)
  end

  it "offers indentation and keyboard navigation after the interview unlocks" do
    user = create_user(role: "Premium")
    sign_in_through_form(user)
    visit problem_interview_path(problem)

    expect(page).to have_content("The editor unlocks")
    expect(page).not_to have_field("Ruby source code")
    user.practice_sessions.for_today(problem).update!(interview_state: "coding", coaching_state: "complexity")
    visit problem_interview_path(problem)

    editor = find_field("Ruby source code")
    editor.set("nums.uniq.size != nums.size")
    editor.send_keys(:tab)
    expect(editor.value).to eq("  nums.uniq.size != nums.size")
    editor.send_keys([ :shift, :tab ])
    expect(editor.value).to eq("nums.uniq.size != nums.size")
    editor.send_keys(:escape, :tab)
    expect(page).to have_css("input[type='submit'][value^='Submit Ruby']:focus")
  end
end
