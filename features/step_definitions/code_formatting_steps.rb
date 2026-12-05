Given("I open the Ruby formatting editor for {string}") do |slug|
  visit problem_path(slug, language: "ruby")
end

Given("my formatting draft is {string}") do |source|
  fill_in "Ruby source code", with: source
end

When("I click Reformat Code") do
  click_button "Reformat Code"
end

Then("my formatting draft should show the formatted line {string}") do |line|
  expect(page).to have_field("Ruby source code", with: "#{line}\n")
end

When("I choose Undo from the editor's Edit menu") do
  within("[data-format-controls]") do
    find("summary", text: "Edit", exact_text: true).click
    click_button "Undo"
  end
end

Then("my formatting draft should be exactly {string}") do |source|
  expect(page).to have_field("Ruby source code", with: source)
end

Then("I should see the formatting message {string}") do |message|
  expect(page).to have_css("[data-format-status]", text: message, wait: 8)
end

Given("I select the {string} tab in the formatting editor") do |language|
  find(:link, text: /\A#{Regexp.escape(language)}(?=\s|\d)/).click
end

Given("I enter {string} in the selected source editor") do |source|
  find("textarea.code-editor").set(source)
end

Then("the selected source editor should show the formatted line {string}") do |line|
  expect(page).to have_css("textarea.code-editor") { |field|
    field.value.chomp == line
  }
end

Then("the selected source editor should contain exactly {string}") do |source|
  expect(page).to have_css("textarea.code-editor") { |field|
    field.value == source
  }
end
