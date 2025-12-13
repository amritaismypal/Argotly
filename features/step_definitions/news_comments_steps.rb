Then(/^I should see "([^"]*)" on news articles$/) do |text|
  expect(page).to have_text(text)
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
  
  comment = NewsComment.create!(
    news_article: article,
    user: user,
    content: comment_text
  )
  
  @bob_comment_id = comment.id
end

Given(/^Alice has commented "([^"]*)" on the news article "([^"]*)"$/) do |comment_text, article_title|
  article = NewsArticle.find_by(title: article_title)
  user = User.find_by(name: 'Alice')
  
  comment = NewsComment.create!(
    news_article: article,
    user: user,
    content: comment_text
  )

  @alice_comment_id = comment.id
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

# Error handling for comment creation - AJAX
When(/^I attempt to post an empty comment to the first news article via AJAX$/) do
  article = NewsArticle.first
  
  expect(page).to have_css('form.news-comment-create-form', wait: 5)
  
  url = "/news_articles/#{article.id}/news_comments"
  payload = {
    news_comment: {
      content: '',
      parent_id: nil
    }
  }

  @last_ajax_response = page.evaluate_async_script(<<~JS, url, payload)
    const url = arguments[0];
    const payload = arguments[1];
    const done = arguments[2];
    
    try {
      const metaTag = document.querySelector('meta[name="csrf-token"]');
      const formInput = document.querySelector('form.news-comment-create-form input[name="authenticity_token"]');
      
      const tokenValue = (metaTag && metaTag.content) || (formInput && formInput.value);
      
      if (!tokenValue) {
        done({ status: 500, data: { errors: ['CSRF token not found in Meta tag OR Form input'] } });
        return;
      }

      fetch(url, {
        method: 'POST',
        headers: {
          'X-CSRF-Token': tokenValue,
          'Content-Type': 'application/json',
          'Accept': 'application/json'
        },
        body: JSON.stringify(payload)
      })
      .then(response => {
        response.json()
          .then(data => {
            done({ status: response.status, data: data });
          })
          .catch(err => {
            done({ status: 500, data: { errors: ['Server returned non-JSON response. Likely a 500 error page or HTML redirect.'] } });
          });
      })
      .catch(err => {
        done({ status: 500, data: { errors: ['Network fetch error: ' + err.message] } });
      });
    } catch (e) {
      done({ status: 500, data: { errors: ['Script execution error: ' + e.message] } });
    }
  JS
end

Then(/^I should receive a JSON error response with status (\d+)$/) do |expected_status|
  expect(@last_ajax_response).to be_present
  
  actual_status = @last_ajax_response['status']
  error_data = @last_ajax_response['data']

  expect(actual_status).to eq(expected_status.to_i), 
    "Expected status #{expected_status} but got #{actual_status}.\nDebugging Data: #{error_data}"
end

Then(/^the error message should include "([^"]*)"$/) do |error_text|
  expect(@last_ajax_response).to be_present
  data = @last_ajax_response['data']
  expect(data).to be_present

  # Logic: Check for 'errors' (array) OR 'error' (string)
  actual_error_message = if data['errors'].present?
                           # Join array if it's a validation error list
                           data['errors'].is_a?(Array) ? data['errors'].join(' ') : data['errors']
                         elsif data['error'].present?
                           # Use the string directly if it's a simple error
                           data['error']
                         else
                           nil
                         end

  # Fail with a helpful message if neither key exists
  expect(actual_error_message).to be_present, 
    "Expected JSON response to contain 'error' or 'errors' keys, but found neither.\nResponse Data: #{data.inspect}"

  # Check if the text matches
  expect(actual_error_message.to_s.downcase).to include(error_text.downcase)
end

# Error handling for comment creation - HTML
When(/^I attempt to post an empty comment to the first news article via HTML$/) do
  # Find the form for the first article
  form = first('div.news-article-wrapper form.news-comment-create-form')
  form.find('input[type="submit"]').click
end

Then(/^I should be redirected to the feed page with an alert "([^"]*)"$/) do |alert_message|
  expect(current_path).to eq(feed_path)
  
  alert_found = page.has_css?('.alert', text: alert_message) ||
                page.has_css?('.alert-danger', text: alert_message) ||
                page.has_css?('.alert-warning', text: alert_message) ||
                page.has_text?(alert_message)
  
  # FIX: Use a simple conditional raise to keep the custom error message
  unless alert_found
    raise RSpec::Expectations::ExpectationNotMetError, 
      "Expected to find alert message '#{alert_message}' but it was not found on the page."
  end
end

# Authorization error handling for update - AJAX
When(/^I attempt to edit Bob's comment via AJAX to say "([^"]*)"$/) do |new_content|
  bob_comment = NewsComment.find(@bob_comment_id)
  article = bob_comment.news_article
  
  visit feed_path
  expect(page).to have_css('.news-comment', wait: 5)
  
  url = "/news_articles/#{article.id}/news_comments/#{bob_comment.id}"
  payload = { news_comment: { content: new_content } }

  @last_ajax_response = page.evaluate_async_script(<<~JS, url, payload)
    const url = arguments[0];
    const payload = arguments[1];
    const done = arguments[2];

    try {
      const csrfToken = document.querySelector('meta[name="csrf-token"]');
      fetch(url, {
        method: 'PATCH',
        headers: {
          'X-CSRF-Token': csrfToken ? csrfToken.content : '',
          'Content-Type': 'application/json',
          'Accept': 'application/json'
        },
        body: JSON.stringify(payload)
      })
      .then(r => r.json().then(d => done({ status: r.status, data: d })))
      .catch(e => done({ status: 500, data: { errors: [e.message] } }));
    } catch (e) {
      done({ status: 500, data: { errors: [e.message] } });
    }
  JS
end

# Authorization error handling for update - HTML
When(/^I attempt to edit Bob's comment via HTML to say "([^"]*)"$/) do |new_content|
  bob_comment = NewsComment.find(@bob_comment_id)
  article = bob_comment.news_article
  
  # Use Rack::Test to submit directly without JavaScript
  page.driver.browser.process(:patch, "/news_articles/#{article.id}/news_comments/#{bob_comment.id}", 'news_comment[content]' => new_content)

  if page.driver.browser.last_response.redirect?
    location = page.driver.browser.last_response["Location"]
    visit location
  end
end

# Validation errors on update - AJAX
When(/^I attempt to update my comment to empty content via AJAX$/) do
  alice_comment = NewsComment.find(@alice_comment_id)
  article = alice_comment.news_article
  
  # Ensure page is loaded
  expect(page).to have_css('body', wait: 5)
  
  # Prepare data
  url = "/news_articles/#{article.id}/news_comments/#{alice_comment.id}"
  payload = {
    news_comment: {
      content: ''
    }
  }

  @last_ajax_response = page.evaluate_async_script(<<~JS, url, payload)
    const url = arguments[0];
    const payload = arguments[1];
    const done = arguments[2]; // Callback is 3rd argument

    try {
      const metaTag = document.querySelector('meta[name="csrf-token"]');
      const formInput = document.querySelector('input[name="authenticity_token"]');
      const tokenValue = (metaTag && metaTag.content) || (formInput && formInput.value);

      if (!tokenValue) {
        done({ status: 500, data: { errors: ['CSRF token not found'] } });
        return;
      }

      fetch(url, {
        method: 'PATCH',
        headers: {
          'X-CSRF-Token': tokenValue,
          'Content-Type': 'application/json',
          'Accept': 'application/json'
        },
        body: JSON.stringify(payload)
      })
      .then(response => {
        response.json().then(data => {
          done({ status: response.status, data: data });
        }).catch(err => {
          done({ status: 500, data: { errors: ['Server returned non-JSON response'] } });
        });
      })
      .catch(err => {
        done({ status: 500, data: { errors: ['Network error: ' + err.message] } });
      });
    } catch (e) {
      done({ status: 500, data: { errors: ['Script error: ' + e.message] } });
    }
  JS
end

# Authorization error handling for delete - AJAX
When(/^I attempt to delete Bob's comment via AJAX$/) do
  bob_comment = NewsComment.find(@bob_comment_id)
  article = bob_comment.news_article
  
  visit feed_path
  expect(page).to have_css('.news-comment', wait: 5)
  
  url = "/news_articles/#{article.id}/news_comments/#{bob_comment.id}"

  # Note: No payload argument here, so `done` is arguments[1]
  @last_ajax_response = page.evaluate_async_script(<<~JS, url)
    const url = arguments[0];
    const done = arguments[1]; // Callback is the last argument

    try {
      const csrfToken = document.querySelector('meta[name="csrf-token"]');
      fetch(url, {
        method: 'DELETE',
        headers: {
          'X-CSRF-Token': csrfToken ? csrfToken.content : '',
          'Accept': 'application/json'
        }
      })
      .then(r => r.json().then(d => done({ status: r.status, data: d })))
      .catch(e => done({ status: 500, data: { errors: [e.message] } }));
    } catch (e) {
      done({ status: 500, data: { errors: [e.message] } });
    }
  JS
end

# Authorization error handling for delete - HTML
When(/^I attempt to delete Bob's comment via HTML$/) do
  bob_comment = NewsComment.find(@bob_comment_id)
  article = bob_comment.news_article
  
  # Use Rack::Test to submit directly without JavaScript
  page.driver.browser.process(:delete, "/news_articles/#{article.id}/news_comments/#{bob_comment.id}")
  
  if page.driver.browser.last_response.redirect?
    location = page.driver.browser.last_response["Location"]
    visit location
  end
end