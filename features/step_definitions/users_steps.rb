# features/step_definitions/users_steps.rb

When(/^I visit the users index$/) do
  visit users_path
end

When(/^I visit the user page for "([^"]*)"$/) do |name|
  user = User.find_by!(name: name)
  visit user_path(user)
end
