# features/step_definitions/dict_steps.rb

Given(/^I am logged in as "([^"]*)"$/) do |email|
  @current_user = User.find_or_create_by!(email: email)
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
      language: @language,
      word: row["word"],
      definition: row["definition"]
    )
  end
end

Then(/^I should see a row with "([^"]*)" and "([^"]*)"$/) do |word, definition|
  within("table") do
    expect(page).to have_selector("tr", text: word)
    expect(page).to have_selector("tr", text: definition)
  end
end

Then(/^I should not see a row with "([^"]*)" and "([^"]*)"$/) do |word, definition|
  within("table") do
    # ensure there's no single table row that contains both the word and definition
    xpath = ".//tr[contains(., \"#{word}\") and contains(., \"#{definition}\")]"
    expect(page).not_to have_xpath(xpath)
  end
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