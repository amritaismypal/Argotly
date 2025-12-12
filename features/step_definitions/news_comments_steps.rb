Then(/^I should see "Sign in to comment" on news articles$/) do
  expect(page).to have_text("Sign in to comment")
end

When(/^I post a comment on the news article "([^"]*)"$/) do |article_title, table|
  article = NewsArticle.find_by(title: article_title)
  
  wrapper = find('div.news-article-wrapper', text: article_title)
  within(wrapper) do
    comment_form = find('form.news-comment-create-form')
    textarea = comment_form.find('textarea')
    
    table.hashes.each do |row|
      textarea.fill_in(with: row['comment'])
    end
    
    submit_button = comment_form.find('input[type="submit"]')
    submit_button.click
  end
  
  @last_comment = table.hashes.first['comment']
end

Then(/^I should see my comment "([^"]*)" on the news article$/) do |comment_text|
  expect(page).to have_text(comment_text, wait: 5)
end

Given(/^Bob has commented "([^"]*)" on the news article "([^"]*)"$/) do |comment_text, article_title|
  article = NewsArticle.find_by(title: article_title)
  user = User.find_by(name: 'Bob')
  
  NewsComment.create!(
    news_article: article,
    user: user,
    content: comment_text
  )
end

When(/^I reply to Bob's comment with "([^"]*)"$/) do |reply_text|
  comment = NewsComment.find_by(content: "Great insights!")
  
  reply_link = find("a.reply-link[data-comment-id='#{comment.id}']")
  reply_link.click
  
  parent_id_field = find("input[name='news_comment[parent_id]']", visible: false)
  parent_id_field.set(comment.id)
  
  textarea = find('form.news-comment-create-form textarea')
  textarea.fill_in(with: reply_text)
  
  submit_button = find('form.news-comment-create-form input[type="submit"]')
  submit_button.click
  
  @last_reply = reply_text
end

Then(/^I should see the reply "([^"]*)" nested under Bob's comment$/) do |reply_text|
  expect(page).to have_text(reply_text, wait: 5)
  reply_element = find('div.news-comment', text: reply_text)
  expect(reply_element).to have_css('div.nested-reply')
end

Then(/^I should see both "([^"]*)" and "([^"]*)" on the news article$/) do |comment1, comment2|
  expect(page).to have_text(comment1)
  expect(page).to have_text(comment2)
end

Given(/^I have commented "([^"]*)" on the news article "([^"]*)"$/) do |comment_text, article_title|
  article = NewsArticle.find_by(title: article_title)
  user = User.find_by(name: 'Alice')
  
  comment = NewsComment.create!(
    news_article: article,
    user: user,
    content: comment_text
  )
  
  @my_comment_id = comment.id
end

When(/^I log out$/) do
  click_link 'Sign Out'
end

When(/^I edit my comment to "([^"]*)"$/) do |new_text|
  comment = NewsComment.find(@my_comment_id)
  edit_link = find("a.edit-comment-link[data-comment-id='#{comment.id}']")
  edit_link.click
  
  edit_form = find("div#edit-form-#{comment.id}")
  textarea = edit_form.find('textarea')
  textarea.clear
  textarea.fill_in(with: new_text)
  
  submit_button = edit_form.find('input[type="submit"]')
  submit_button.click
  
  @updated_comment = new_text
end

Then(/^I should see "([^"]*)" instead of "([^"]*)"$/) do |new_text, old_text|
  expect(page).to have_text(new_text)
  expect(page).not_to have_text(old_text)
end

Then(/^I should see the edited indicator$/) do
  expect(page).to have_text('(edited)')
end

When(/^I delete my comment$/) do
  comment = NewsComment.find(@my_comment_id)
  delete_link = find("a.delete-comment-link[data-comment-id='#{comment.id}']")
  delete_link.click
  
  accept_alert
end

Then(/^I should see reply button for the "([^"]*)" comment$/) do |comment_content|
  comment = find('div.news-comment', text: comment_content)
  within(comment) do
    expect(comment).to have_css("a.reply-link")
  end
end

Then(/^I should not see edit button for the "([^"]*)" comment$/) do |comment_content|
  comment = find('div.news-comment', text: comment_content)
  within(comment) do
    expect(comment).not_to have_css("a.edit-comment-link")
  end
end

Then(/^I should not see delete button for the "([^"]*)" comment$/) do |comment_content|
  comment = find('div.news-comment', text: comment_content)
  within(comment) do
    expect(comment).not_to have_css("a.delete-comment-link")
  end
end

Then(/^the comment should display "([^"]*)" as the author$/) do |author_name|
  comment = find('div.news-comment', text: "Timestamped comment")
  expect(comment).to have_text(author_name)
end

Then(/^the comment should display a timestamp$/) do
  comment = find('div.news-comment', text: "Timestamped comment")
  expect(comment).to have_css('time')
end

When(/^I reply to my comment with "([^"]*)"$/) do |reply_text|
  comment = NewsComment.find(@my_comment_id)
  
  reply_link = find("a.reply-link[data-comment-id='#{comment.id}']")
  reply_link.click
  
  parent_id_field = find("input.parent-id-field", visible: false)
  parent_id_field.set(comment.id)
  
  textarea = find('form.news-comment-create-form textarea')
  textarea.fill_in(with: reply_text)
  
  submit_button = find('form.news-comment-create-form input[type="submit"]')
  submit_button.click
  
  new_comment = NewsComment.find_by(content: reply_text)
  @my_comment_id = new_comment.id if new_comment
end

When(/^I reply to the nested reply with "([^"]*)"$/) do |reply_text|
  deepest_comment = NewsComment.order(created_at: :desc).first
  
  reply_link = find("a.reply-link[data-comment-id='#{deepest_comment.id}']")
  reply_link.click
  
  parent_id_field = find("input.parent-id-field", visible: false)
  parent_id_field.set(deepest_comment.id)
  
  textarea = find('form.news-comment-create-form textarea')
  textarea.fill_in(with: reply_text)
  
  submit_button = find('form.news-comment-create-form input[type="submit"]')
  submit_button.click
end

Then(/^I should see a proper comment thread structure with 3 levels of nesting$/) do
  parent_comment = find('div.news-comment', text: "Parent comment")
  
  replies_div = parent_comment.find('div.news-replies')
  first_reply = replies_div.find('div.news-comment', text: "My reply")
  
  nested_replies = first_reply.find('div.news-replies')
  second_reply = nested_replies.find('div.news-comment', text: "Bob's reply")
  
  expect(parent_comment).to be_present
  expect(first_reply).to be_present
  expect(second_reply).to be_present
end
