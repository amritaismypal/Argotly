# features/step_definitions/posts_crud_steps.rb
# Only define steps that are unique to posts CRUD and not already in web_steps.rb or dict_steps.rb

# Note: "I am logged in as" step is defined in dict_steps.rb and only sets @current_user
# For profile page access, we need to also set the session

Given(/^I am logged in for profile access as "([^"]*)"$/) do |email|
  user = User.find_or_create_by!(email: email)
  @current_user = user
  page.set_rack_session(user_id: user.id, user_name: user.name, user_email: user.email)
end

Then(/^I should see "([^"]*)" within the post "([^"]*)"$/) do |text, post_content|
  post = Post.find_by!(content: post_content)
  within("#post-#{post.id}") do
    expect(page).to have_content(text)
  end
end

Then(/^I should not see "([^"]*)" within the post "([^"]*)"$/) do |text, post_content|
  post = Post.find_by!(content: post_content)
  within("#post-#{post.id}") do
    expect(page).not_to have_content(text)
  end
end

Then(/^I should see an error message about content$/) do
  expect(page).to have_content(/content/i)
end

When(/^I click "([^"]*)" for the post "([^"]*)"$/) do |action, post_content|
  post = Post.find_by!(content: post_content)
  within("#post-#{post.id}") do
    click_link_or_button action
  end
end

When(/^I fill in the edit field with "([^"]*)"$/) do |value|
  find('textarea[name*="content"]', visible: true).set(value)
end

When(/^I save the changes$/) do
  click_button 'Save'
end

Then(/^the post should be in "([^"]*)"$/) do |language_name|
  expect(page).to have_css(".language-chip", text: language_name)
end

When(/^I confirm the deletion$/) do
  page.driver.browser.switch_to.alert.accept if page.driver.is_a?(Capybara::Selenium::Driver)
end

When(/^I try to create a post without logging in$/) do
  post posts_path, params: { post: { content: "Unauthorized post", language_id: Language.first.id } }
end

When(/^I try to update a post without logging in$/) do
  post_to_update = Post.first
  patch post_path(post_to_update), params: { post: { content: "Hacked" } }
end

When(/^I try to delete a post without logging in$/) do
  post_to_delete = Post.first
  delete post_path(post_to_delete)
end

When(/^I try to access the profile page without logging in$/) do
  visit profile_path
end

Then(/^I should be on the feed page$/) do
  expect(current_path).to eq(root_path)
end

When(/^I select "([^"]*)" from the language dropdown$/) do |language_name|
  within('.edit-post-form') do
    select language_name, from: 'language_id'
  end
end
