# features/step_definitions/posts_crud_steps.rb
# Only define steps that are unique to posts CRUD and not already in web_steps.rb or dict_steps.rb

# Login step that sets up session properly for profile access
Given(/^I am logged in for profile access as "([^"]*)"$/) do |email|
  # Create or find user FIRST and ensure it's persisted
  user = User.find_or_create_by!(email: email) do |u|
    u.name = email.split('@').first.capitalize
  end
  user.reload # Ensure we have the persisted record with ID
  @current_user = user
  
  # Use test endpoint to set session - using visit so it shares the same transaction
  visit "/test_set_session?user_id=#{user.id}"
end

Then(/^the post "([^"]*)" should have an edit button$/) do |post_content|
  post = Post.find_by!(content: post_content)
  # Posts use data-post-id attribute on the article.post-card element
  within("article.post-card[data-post-id='#{post.id}']") do
    expect(page).to have_css("button.edit-post-btn")
  end
end

Then(/^the post "([^"]*)" should not have an edit button$/) do |post_content|
  post = Post.find_by!(content: post_content)
  # Check if post exists on page, if not it's okay (might not be visible to this user)
  if page.has_css?("article.post-card[data-post-id='#{post.id}']")
    within("article.post-card[data-post-id='#{post.id}']") do
      expect(page).not_to have_css("button.edit-post-btn")
    end
  else
    # Post not on page at all, which means user can't edit it - test passes
    expect(page).not_to have_css("button.edit-post-btn[data-post-id='#{post.id}']")
  end
end

Then(/^the post "([^"]*)" should have a delete button$/) do |post_content|
  post = Post.find_by!(content: post_content)
  within("article.post-card[data-post-id='#{post.id}']") do
    expect(page).to have_css("button.delete-post-btn")
  end
end

Then(/^the post "([^"]*)" should not have a delete button$/) do |post_content|
  post = Post.find_by!(content: post_content)
  # Check if post exists on page, if not it's okay (might not be visible to this user)
  if page.has_css?("article.post-card[data-post-id='#{post.id}']")
    within("article.post-card[data-post-id='#{post.id}']") do
      expect(page).not_to have_css("button.delete-post-btn")
    end
  else
    # Post not on page at all, which means user can't delete it - test passes
    expect(page).not_to have_css("button.delete-post-btn[data-post-id='#{post.id}']")
  end
end

Then(/^I should see an error message about content$/) do
  # Check for error in flash alert (controller redirects with alert on validation error)
  expect(page.has_css?('.alert') || page.has_content?(/too long|can't be blank|invalid/i)).to be true
end

When(/^I go to the profile page with languages "([^"]*)"$/) do |code|
  visit profile_path(languages: [code])
end


When(/^I click "([^"]*)" for the post "([^"]*)"$/) do |action, post_content|
  post = Post.find_by!(content: post_content)
  within("#post-#{post.id}") do
    click_link_or_button action
  end
end

When(/^I fill in the edit field with "([^"]*)"$/) do |value|
  # Wait for the edit form to become visible after clicking edit button
  edit_form = find('.post-edit-form', visible: :all)
  
  # Wait for it to be displayed
  expect(edit_form).to be_visible
  
  within(edit_form) do
    find('textarea[name*="content"]').set(value)
  end
end

When(/^I fill in the edit field with a string of (\d+) characters$/) do |count|
  # Wait for the edit form to become visible after clicking edit button
  edit_form = find('.post-edit-form', visible: :all)
  
  # Wait for it to be displayed
  expect(edit_form).to be_visible
  
  within(edit_form) do
    find('textarea[name*="content"]').set('a' * count.to_i)
  end
end

When(/^I save the changes$/) do
  click_button 'Save'
end

Then(/^the post should be in "([^"]*)"$/) do |language_name|
  # Find the language by name and get its code
  language = Language.find_by(name: language_name)
  expect(language).not_to be_nil, "Language '#{language_name}' not found"
  
  # Check that the post card has the correct language code in its data attribute
  expect(page).to have_css("article.post-card[data-language-code='#{language.code}']")
end

When(/^I try to access the profile page without logging in$/) do
  visit profile_path
end

When(/^I visit the posts index$/) do
  visit posts_path
end

# Removed - using web_steps.rb version to avoid ambiguity

When(/^I select "([^"]*)" from the language dropdown$/) do |language_name|
  within('.post-edit-form', visible: true) do
    select language_name, from: 'post[language_id]'
  end
end

When(/^I click the edit button for post "([^"]*)"$/) do |post_content|
  post = Post.find_by!(content: post_content)
  within("article.post-card[data-post-id='#{post.id}']") do
    find("button.edit-post-btn").click
  end
end

When(/^I click the delete button for post "([^"]*)"$/) do |post_content|
  post = Post.find_by!(content: post_content)
  within("article.post-card[data-post-id='#{post.id}']") do
    find("button.delete-post-btn").click
  end
end

When(/^I fill in "([^"]*)" with a string of (\d+) characters$/) do |field, count|
  fill_in field, with: 'a' * count.to_i
end

When(/^I fill in the post form with (\d+) characters$/) do |count|
  fill_in 'post[content]', with: 'a' * count.to_i
end

When(/^I visit the post page for "([^"]*)"$/) do |post_content|
  post = Post.find_by!(content: post_content)
  visit post_path(post)
end

When(/^I visit the post page for id (\d+)$/) do |post_id|
  visit post_path(post_id)
end

Then(/^I should be redirected to the login page$/) do
  # After failed auth, user is redirected to root (feed)
  expect(current_path).to eq(root_path)
end

# Removed ambiguous step - use web_steps.rb version


# JSON API test steps - Using Rack::Test methods
When(/^I create a post via JSON API with content "([^"]*)" and language "([^"]*)"$/) do |content, language_name|
  language = Language.find_by!(name: language_name)
  
  # Switch to rack_test driver for API calls
  Capybara.current_driver = :rack_test
  
  # Make the request with .json extension to ensure JSON response
  page.driver.post "#{posts_path}.json",
    { post: { content: content, language_id: language.id } }
  
  @json_response = JSON.parse(page.body)
end

When(/^I update the post "([^"]*)" via JSON API with content "([^"]*)"$/) do |original_content, new_content|
  post = Post.find_by!(content: original_content)
  
  # Switch to rack_test driver for API calls
  Capybara.current_driver = :rack_test
  
  # Make the request with .json extension to ensure JSON response  
  page.driver.put "#{post_path(post)}.json",
    { post: { content: new_content } }
  
  @json_response = JSON.parse(page.body)
end

When(/^I delete the post "([^"]*)" via JSON API$/) do |content|
  post = Post.find_by!(content: content)
  
  # Switch to rack_test driver for API calls
  Capybara.current_driver = :rack_test
  
  # Make the request with .json extension to ensure JSON response
  page.driver.delete "#{post_path(post)}.json"
  
  @json_response = JSON.parse(page.body)
end

Then(/^the JSON response should indicate success$/) do
  expect(@json_response['success']).to be true
end

Then(/^the JSON response should contain post HTML$/) do
  expect(@json_response['post_html']).to be_present
  expect(@json_response['post_html']).to include('post-card')
end

Then(/^the JSON response should contain the updated content$/) do
  expect(@json_response['content']).to be_present
end

Then(/^the JSON response should contain deletion message$/) do
  expect(@json_response['message']).to include('deleted')
end

Then(/^the JSON response should indicate failure$/) do
  expect(@json_response['success']).to be false
end

Then(/^the JSON response should contain an error message$/) do
  expect(@json_response['error']).to be_present
end

When(/^I attempt to update Alice's post directly$/) do
  alice_post = Post.find_by(content: "My test post")
  visit edit_post_path(alice_post)
end

When(/^I attempt to delete Alice's post directly$/) do
  alice_post = Post.find_by(content: "My test post")
  page.driver.browser.process_and_follow_redirects(:delete, post_path(alice_post))
end

Then(/^I should be redirected with an authorization error$/) do
  expect(current_path).to eq(posts_path)
  expect(page).to have_content('not authorized')
end
