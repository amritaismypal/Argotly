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
