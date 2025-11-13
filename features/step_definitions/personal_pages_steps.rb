# features/step_definitions/personal_pages_steps.rb

When(/^I visit the personal posts page for "([^"]*)"$/) do |name_or_email|
  user = User.find_by(name: name_or_email) || User.find_by!(email: name_or_email)
  visit user_posts_path(user_id: user.id)
end

When(/^I visit the personal dictionary page for "([^"]*)"$/) do |name_or_email|
  user = User.find_by(name: name_or_email) || User.find_by!(email: name_or_email)
  visit user_dictionary_path(user_id: user.id)
end

Then(/^I should be on the personal posts page for "([^"]*)"$/) do |name_or_email|
  user = User.find_by(name: name_or_email) || User.find_by!(email: name_or_email)
  expect(page).to have_current_path(user_posts_path(user_id: user.id))
end

Then(/^I should be on the personal dictionary page for "([^"]*)"$/) do |name_or_email|
  user = User.find_by(name: name_or_email) || User.find_by!(email: name_or_email)
  expect(page).to have_current_path(user_dictionary_path(user_id: user.id))
end

Given("the following dictionary entries exist for user {string}:") do |user_name, table|
  user = User.find_by!(name: user_name)
  table.hashes.each do |row|
    language = Language.find_by!(name: row.fetch("language"))
    MyPersonalDict.create!(
      user:       user,
      language:   language,
      word:       row.fetch("word"),
      definition: row.fetch("definition")
    )
  end
end

When(/^I click "([^"]*)"$/) do |text|
  click_link_or_button text
end
