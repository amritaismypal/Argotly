# features/step_definitions/dict_steps.rb

Given(/^I am logged in as "([^"]*)"$/) do |email|
  user = User.find_or_create_by!(email: email) do |u|
    u.name ||= email.split('@').first.capitalize
  end
  user.reload
  @current_user = user
  visit "/test_set_session?user_id=#{user.id}"
end

Given(/the following languages exist:/) do |table|
  table.hashes.each do |language_attributes|
    Language.create!(language_attributes)
  end
end

When(/^I view my "([^"]*)" personal dictionary$/) do |language_name|
  @language = Language.find_by(name: language_name)
  visit user_language_path(language_id: @language.id, user_id: @current_user.id)
end

Given(/^the following words exist for that user and language:$/) do |words|
  words.hashes.each do |row|
    MyPersonalDict.create!(
      user_id: @current_user.id,
      language: @language.name,
      word: row["word"],
      definition: row["definition"]
    )
  end
end

Then(/^I should see a row with "([^"]*)" and "([^"]*)"$/) do |word, definition|
  xpath = "//*[contains(normalize-space(.), #{word.inspect}) and " \
          "contains(normalize-space(.), #{definition.inspect})]"
  expect(page).to have_xpath(xpath)
end

Then(/^I should not see a row with "([^"]*)" and "([^"]*)"$/) do |word, definition|
  xpath = "//*[contains(normalize-space(.), #{word.inspect}) and " \
          "contains(normalize-space(.), #{definition.inspect})]"
  expect(page).not_to have_xpath(xpath)
end

Then(/I should see all of the words/) do
  MyPersonalDict.all.each do |row|
    step %(I should see a row with "#{row.word}" and "#{row.definition}")
  end
end

When(/^I follow the "([^"]*)" link in "([^"]*)"$/) do |link, word|
  within(:xpath, "//tr[contains(., '#{word}')]") do
    click_link(link)
  end
end