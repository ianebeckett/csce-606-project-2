When("I submit this indented source:") do |source|
  @indented_source = source
  language_name = Attempt.language_name(@editor_language)
  fill_in "#{language_name} source code", with: source
  click_button "Submit #{language_name} solution"
end

Then("my pending submission keeps the indentation I entered") do
  expect(page).to have_content("Pending")
  expect(@user.attempts.sole.code.gsub(/\r\n?/, "\n")).to eq(@indented_source)
end

Then("I can retry with my indentation intact") do
  expect(page.status_code).to eq(503)
  expect(page).to have_content("not queued")
  language_name = Attempt.language_name(@editor_language)
  expect(page.find_field("#{language_name} source code").value.gsub(/\r\n?/, "\n")).to eq(@indented_source)
  expect(@user.attempts).to be_empty
end
