When("I open the {string} practice editor") do |language|
  @editor_language = language
  @problem = Problem.find_by!(slug: "contains-duplicate")
  visit problem_path(@problem, language: language)
  expect(page).to have_css("[data-syntax-language='#{language}']")
end

When("I submit unfinished source containing markup") do
  @editor_source = "unfinished(<script>alert('source')</script>\n"
  name = Attempt.language_name(@editor_language)
  fill_in "#{name} source code", with: @editor_source
  click_button "Submit #{name} solution"
end

Then("my unfinished source and selected language are saved unchanged") do
  attempt = @user.attempts.order(:id).last
  expect(attempt.code.gsub(/\r\n?/, "\n")).to eq(@editor_source)
  expect(attempt.language).to eq(@editor_language)
  expect(page).to have_content("Pending")
end

Then("the editor retains the unchanged source after the queue rejects it") do
  expect(page.status_code).to eq(503)
  expect(page).to have_content("not queued")
  expect(page.find_field("Python source code").value.gsub(/\r\n?/, "\n")).to eq(@editor_source)
  expect(page).to have_css("[data-syntax-language='python']")
  expect(page).not_to have_css(".code-editor-container script")
  expect(Attempt.count).to eq(@pending_count)
end

Then("the locked interview has no highlighting editor") do
  expect(page).not_to have_css("[data-syntax-language]")
  expect(page).to have_content("The editor unlocks")
end

Then("the unlocked interview offers the Ruby highlighting editor") do
  expect(page).to have_field("Ruby source code")
  expect(page).to have_css("[data-syntax-language='ruby']")
end
