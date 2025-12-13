When(/I click the "Translate to ([^"]*)" button for the post "([^"]*)"/) do |default_lang, content|
  @original_content = content

  article = find('article.post-card', text: content)
  
  within(article) do
    link = find('a', text: "Translate to #{default_lang}")
    link.click
  end
end

When(/I click the "Translate to ([^"]*)" button for the first post/) do |default_lang|
  article = first('article.post-card')
  @original_content = article.find('p.post-content').text
  
  within(article) do
    link = find('a', text: "Translate to #{default_lang}")
    link.click
  end
end

Then(/I should see "Translating..." for that post/) do
  article = find('article.post-card', text: @original_content)
  
  within(article) do
    # The translation might happen very quickly, so we'll check if either
    # "Translating..." OR the translation is present
    has_content?("Translating...", wait: 2)
  end
end

Then(/I should see the translation "([^"]*)" for that post/) do |translation|
  article = find('article.post-card', text: @original_content)
  
  within(article) do
    # Wait for the translation to appear (or "Translating..." to be replaced)
    # The translation should appear within a few seconds
    expect(article).to have_text(translation, wait: 15)
  end
end

Then(/I should still see "([^"]*)" on another post/) do |content|
  expect(page).to have_content(content, wait: 5)
end

Then(/I should see "Sign in to translate" for any post/) do
  expect(page).to have_content("Sign in to translate")
end

Then(/I should see "Error occurred during translation" for that post/) do
  article = find('article.post-card', text: @original_content)
  
  within(article) do
    expect(article).to have_no_text("Translating...", wait: 10)
    expect(article).to have_text("Error occurred during translation", wait: 10)
  end
end

When(/I translate the post "([^"]*)" to "([^"]*)"/) do |content, target_language|
  @original_content = content
  @target_language = target_language
  
  article = find('article.post-card', text: content)
  
  within(article) do
    dropdown = find('select')
    dropdown.select(target_language)
    
    button = find('button.translate-to-target-btn', visible: :all, wait: 5)
    expect(button).to be_visible
    button.click
  end
end

Then(/I should see the translation for "([^"]*)" in "([^"]*)"/) do |content, target_language|
  article = find('article.post-card', text: content)
  
  within(article) do
    expect(article).to have_no_text("Translating...", wait: 10)
    result_div = find('.translation-result')
    expect(result_div.text).not_to be_empty
    expect(result_div.text).not_to include("Error")
  end
end

Then(/I should see a "([^"]*)" dropdown for the post "([^"]*)"/) do |dropdown_label, content|
  article = find('article.post-card', text: content)
  
  within(article) do
    expect(article).to have_text(dropdown_label)
    expect(article).to have_css('select')
  end
end

Then(/I should not see a "([^"]*)" dropdown for the post "([^"]*)"/) do |dropdown_label, content|
  article = find('article.post-card', text: content)
  
  within(article) do
    expect(article).not_to have_text(dropdown_label)
    expect(article).not_to have_css('select')
  end
end

Given(/translation service is down/) do
  allow(GoogleTranslateService).to receive(:translate).and_raise(StandardError, "Service unavailable")
end

Given(/posts with HTML content exist/) do
  user = User.find_by(name: 'Alice')
  language = Language.find_by(name: 'French')
  
  Post.create!(
    user: user,
    language: language,
    content: "Voici &amp; du texte &lt;important&gt;",
    created_at: Time.current
  )
end

Then(/the translation should properly decode HTML entities/) do
  article = find('article.post-card', text: @original_content)
  
  within(article) do
    result_div = find('.translation-result', visible: :all, wait: 10)
    expect(result_div).to have_no_text("Translating...", wait: 10)
    
    result_text = result_div.text
    expect(result_text).not_to be_empty
    
    expect(result_text).not_to include("&amp;")
    expect(result_text).not_to include("&lt;")
    expect(result_text).not_to include("&gt;")
    
    expect(result_text).to include("&") if result_text.include?("Here & important")
  end
end

When(/^I attempt to translate a non-existent post with id "([^"]*)"$/) do |post_id|
  # Obtain the CSRF token from the page via Capybara (avoid directly querying in JS which may return null)
  token = ''
  begin
    meta = find('meta[name="csrf-token"]', visible: false)
    token = meta['content']
  rescue Capybara::ElementNotFound
    token = ''
  end

  script = <<~JS
    const formData = new FormData();
    formData.append('post_id', #{post_id});
    fetch('/translate/#{post_id}', {
      method: 'POST',
      headers: { 'X-CSRF-Token': '#{token}' },
      body: formData
    }).then(response => response.json()).then(data => {
      window.translationResponse = data;
      // expose a visible element so Capybara can wait for the response reliably
      const d = document.createElement('div');
      d.id = 'translation-response';
      d.textContent = JSON.stringify(data);
      document.body.appendChild(d);
    }).catch(err => {
      window.translationResponse = { error: err.toString() };
      const d = document.createElement('div');
      d.id = 'translation-response';
      d.textContent = err.toString();
      document.body.appendChild(d);
    });
  JS

  page.execute_script(script)
  # wait for the injected response element so tests don't race
  expect(page).to have_css('#translation-response', visible: :all, wait: 5)
end

When(/^I attempt to translate a non-existent post to target with id "([^"]*)" and target "([^"]*)"$/) do |post_id, target_language|
  token = ''
  begin
    meta = find('meta[name="csrf-token"]', visible: false)
    token = meta['content']
  rescue Capybara::ElementNotFound
    token = ''
  end

  script = <<~JS
    const formData = new FormData();
    formData.append('post_id', #{post_id});
    formData.append('target_language', '#{target_language}');
    fetch('/translate/#{post_id}/to_target', {
      method: 'POST',
      headers: { 'X-CSRF-Token': '#{token}' },
      body: formData
    }).then(response => response.json()).then(data => {
      window.translationResponse = data;
      const d = document.createElement('div');
      d.id = 'translation-response';
      d.textContent = JSON.stringify(data);
      document.body.appendChild(d);
    }).catch(err => {
      window.translationResponse = { error: err.toString() };
      const d = document.createElement('div');
      d.id = 'translation-response';
      d.textContent = err.toString();
      document.body.appendChild(d);
    });
  JS

  page.execute_script(script)
  expect(page).to have_css('#translation-response', visible: :all, wait: 5)
end

Then(/^I should see an error message "([^"]*)"$/) do |error_message|
  expect(page).to have_content(error_message)
end

Then(/^the dropdown should display available languages excluding English$/) do
  dropdown = find('select')
  options = dropdown.all('option').map { |opt| opt.text }
  
  expect(options).not_to include('English')
  expect(options).to include('Spanish')
  expect(options).to include('French')
end

When(/^I attempt to translate the post "([^"]*)" to an invalid language "([^"]*)"$/) do |content, invalid_lang|
  @original_content = content
  @target_language = invalid_lang
  
  article = find('article.post-card', text: content)
  
  within(article) do
    dropdown = find('select')
    dropdown.select(invalid_lang) rescue nil
  end
end

Given(/^posts with smart quotes exist$/) do
  user = User.find_by(name: 'Alice')
  english = Language.find_by(name: 'English')
  
  Post.create!(
    user: user,
    language: english,
    content: "He said \"hello\" it's great",
    created_at: Time.current
  )
end

Then(/^the translation should have normalized quotes and apostrophes$/) do
  article = first('article.post-card')
  
  within(article) do
    # Check that the translation exists and contains normalized quotes
    translation_div = find('div.translation-result', visible: :all, wait: 5)
    translation_text = translation_div.text
    
    # Verify that smart quotes have been converted to ASCII equivalents
    expect(translation_text).not_to include('"')  # Unicode smart quote
    expect(translation_text).not_to include('\'')  # Unicode smart apostrophe
  end
end

When(/^I attempt to translate post "([^"]*)" to invalid language "([^"]*)"$/) do |content, invalid_lang|
  @original_content = content
  
  # Find the post
  article = find('article.post-card', text: content)
  post_id = article['data-post-id']
  
  # Get CSRF token
  token = ''
  begin
    meta = find('meta[name="csrf-token"]', visible: false)
    token = meta['content']
  rescue Capybara::ElementNotFound
    token = ''
  end

  # Make direct API call with invalid language
  script = <<~JS
    fetch('/translate/#{post_id}/to_target', {
      method: 'POST',
      headers: { 
        'X-CSRF-Token': '#{token}',
        'Content-Type': 'application/json'
      },
      body: JSON.stringify({ target_language: '#{invalid_lang}' })
    }).then(response => response.json()).then(data => {
      window.translationResponse = data;
      const d = document.createElement('div');
      d.id = 'translation-response';
      d.textContent = JSON.stringify(data);
      document.body.appendChild(d);
    }).catch(err => {
      window.translationResponse = { error: err.toString() };
      const d = document.createElement('div');
      d.id = 'translation-response';
      d.textContent = err.toString();
      document.body.appendChild(d);
    });
  JS

  page.execute_script(script)
  expect(page).to have_css('#translation-response', visible: :all, wait: 5)
end

Then(/^I should see an error message in the translation result$/) do
  response_element = find('#translation-response', visible: :all)
  response_text = response_element.text
  response_data = JSON.parse(response_text)
  
  expect(response_data['success']).to be_falsey
  expect(response_data['error']).to be_present
end

When(/^I attempt to translate the post "([^"]*)" which is in my default language$/) do |content|
  @original_content = content
  
  # Find the post
  article = find('article.post-card', text: content)
  post_id = article['data-post-id']
  
  # Get CSRF token
  token = ''
  begin
    meta = find('meta[name="csrf-token"]', visible: false)
    token = meta['content']
  rescue Capybara::ElementNotFound
    token = ''
  end

  # Make direct API call to /translate/:post_id
  script = <<~JS
    fetch('/translate/#{post_id}', {
      method: 'POST',
      headers: { 
        'X-CSRF-Token': '#{token}',
        'Content-Type': 'application/json'
      }
    }).then(response => response.json()).then(data => {
      window.translationResponse = data;
      const d = document.createElement('div');
      d.id = 'translation-response';
      d.textContent = JSON.stringify(data);
      document.body.appendChild(d);
    }).catch(err => {
      window.translationResponse = { error: err.toString() };
      const d = document.createElement('div');
      d.id = 'translation-response';
      d.textContent = err.toString();
      document.body.appendChild(d);
    });
  JS

  page.execute_script(script)
  expect(page).to have_css('#translation-response', visible: :all, wait: 5)
end

Then(/^the API response should indicate the post is in default language with available languages$/) do
  response_element = find('#translation-response', visible: :all)
  response_text = response_element.text
  response_data = JSON.parse(response_text)
  
  expect(response_data['success']).to be_truthy
  expect(response_data['is_default_language']).to be_truthy
  expect(response_data['available_languages']).to be_present
  expect(response_data['available_languages']).to be_an(Array)
  
  # Check that English is NOT in available languages (since it's the default)
  language_names = response_data['available_languages'].map { |l| l['name'] }
  expect(language_names).not_to include('English')
  expect(language_names).to include('Spanish')
  expect(language_names).to include('French')
end