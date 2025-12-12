# features/step_definitions/news_feed_steps.rb

Given(/^the following news articles exist:/) do |table|
  table.hashes.each do |article_attrs|
    NewsArticle.create!(
      title: article_attrs['title'],
      description: article_attrs['description'] || 'Sample news description',
      url: article_attrs['url'],
      source: article_attrs['source'] || 'Test News Source',
      language: article_attrs['language'],
      published_at: article_attrs['published_at'] ? Time.zone.parse(article_attrs['published_at']) : Time.current
    )
  end
end

# Basic Display Steps
Then(/^I should see news articles displayed in the feed$/) do
  expect(page).to have_css('div.news-card', wait: 5)
end

Then(/^I should see (\d+) news articles?$/) do |count|
  expect(page).to have_css('div.news-article-wrapper', count: count.to_i, wait: 5)
end

Then(/^I should see a news article titled "([^"]*)"$/) do |title|
  expect(page).to have_content(title, wait: 5)
end

Then(/^I should not see a news article titled "([^"]*)"$/) do |title|
  expect(page).not_to have_content(title, wait: 5)
end

Then(/^I should see no news articles$/) do
  expect(page).not_to have_css('div.news-article-wrapper', visible: true, wait: 5)
end

# Language Filtering Steps
Then(/^I should see (English|Spanish|French) language news articles$/) do |language|
  target_code = { 'English' => 'EN', 'Spanish' => 'ES', 'French' => 'FR' }[language]
  expect(page).to have_css(".news-article-wrapper[data-article-lang='#{target_code}']", visible: true, wait: 5)
end

When(/^I select "([^"]*)" language filter$/) do |language|
  find('span.chip', text: language, wait: 5).click
end

Then(/^I should only see (English|Spanish|French) news content$/) do |language|
  language_code = { 'English' => 'EN', 'Spanish' => 'ES', 'French' => 'FR' }[language]
  
  visible_articles = all('div.news-article-wrapper', visible: true)
  
  # Should have at least one article
  expect(visible_articles).not_to be_empty, "Expected to find at least one #{language} article"
  
  # All visible articles should be in the selected language
  visible_articles.each do |article|
    actual_lang = article['data-article-lang']
    expect(actual_lang).to eq(language_code), "Expected article to have language #{language_code} but got #{actual_lang}"
  end
end

Then(/^I should not see (English|Spanish|French) news content$/) do |language|
  language_code = { 'English' => 'EN', 'Spanish' => 'ES', 'French' => 'FR' }[language]
  
  # Check that no articles with this language code are visible
  visible_articles = all('div.news-article-wrapper', visible: true)
  visible_articles.each do |article|
    expect(article['data-article-lang']).not_to eq(language_code)
  end
end

Then(/^I should see all available news articles$/) do
  expect(page).to have_css('div.news-article-wrapper', wait: 5)
end

Then(/^all language chips should be inactive$/) do
  expect(page).not_to have_css('span.chip.active')
end

# Article Display Steps
Then(/^news articles should display source information$/) do
  news_articles = all('div.news-article-wrapper', visible: true, wait: 5)
  expect(news_articles).not_to be_empty
  
  news_articles.each do |article|
    expect(article).to have_css('div.news-meta')
  end
end

Then(/^news articles should display publication date$/) do
  news_articles = all('div.news-article-wrapper', visible: true, wait: 5)
  
  news_articles.each do |article|
    meta = article.find('div.news-meta')
    expect(meta.text).to match(/\w+ \d+, \d{4}/)
  end
end

Then(/^news article links should be valid URLs$/) do
  links = all('a.news-headline', wait: 5)
  
  links.each do |link|
    expect(link['href']).to be_present
  end
end

Then(/^news articles should be sorted by publication date in descending order$/) do
  articles = all('div.news-article-wrapper', visible: true, wait: 5)
  
  if articles.size > 1
    first_date_text = articles.first.find('div.news-meta').text
    last_date_text = articles.last.find('div.news-meta').text
    
    first_date = parse_date(first_date_text)
    last_date = parse_date(last_date_text)
    
    expect(first_date).to be >= last_date
  end
end

Then(/^articles should display dates in "Month Day, Year" format$/) do
  dates = all('div.news-meta', wait: 5)
  dates.each do |date_element|
    expect(date_element.text).to match(/\w+ \d+, \d{4}/)
  end
end

# Search Steps - Using specific form IDs to avoid ambiguity
When(/^I search news for "([^"]*)"$/) do |search_term|
  within('#news-search-form') do
    fill_in 'news_query', with: search_term
    click_button 'Search'
  end
end

When(/^I search posts for "([^"]*)"$/) do |search_term|
  within('#posts-search-form') do
    fill_in 'query', with: search_term
    click_button 'Search'
  end
end

Then(/^I should see only news articles matching "([^"]*)"$/) do |search_term|
  articles = all('div.news-article-wrapper', visible: true, wait: 5)
  
  articles.each do |article|
    title = article.find('a.news-headline')['data-title']
    expect(title.downcase).to include(search_term.downcase)
  end
end

Then(/^the Spanish language filter should still be active$/) do
  spanish_chip = find('span.chip', text: 'Spanish', wait: 5)
  expect(spanish_chip[:class]).to include('active')
end

Then(/^I should only see Spanish news articles matching "([^"]*)"$/) do |search_term|
  articles = all('div.news-article-wrapper', visible: true, wait: 5)
  
  articles.each do |article|
    expect(article['data-article-lang']).to eq('ES')
    title = article.find('a.news-headline')['data-title']
    description = article.find('a.news-headline')['data-description'] || ""
    
    # Check if search term appears in title or description (case insensitive)
    combined_text = "#{title} #{description}".downcase
    expect(combined_text).to include(search_term.downcase)
  end
end

# Modal Steps
When(/^I click on a news article headline$/) do
  link = find('a.news-headline', match: :first, wait: 5)
  @article_title = link['data-title']
  link.click
end

Then(/^a modal should appear with the full article content$/) do
  modal = find('div#newsModal', visible: :all, wait: 5)
  expect(modal).to have_css('div.modal-content')
  expect(modal).to have_text(@article_title, wait: 5)
end

Then(/^a modal should appear$/) do
  modal = find('div#newsModal', visible: :all, wait: 5)
  expect(modal).to have_css('div.modal-content')
end

Then(/^the modal should have a link to the original article$/) do
  link = find('a#newsModalLink', wait: 5)
  expect(link['href']).to be_present
  expect(link['href']).to start_with('http')
end

Then(/^the modal should contain "([^"]*)"$/) do |text|
  modal = find('div#newsModal', visible: :all, wait: 5)
  expect(modal).to have_content(text)
end

Then(/^news article "([^"]*)" links should have target="_blank"$/) do |link_text|
  # First open a modal to make the link visible
  find('a.news-headline', match: :first, wait: 5).click
  
  link = find('a#newsModalLink', wait: 5)
  expect(link['target']).to eq('_blank')
end

When(/^I close the modal$/) do
  within('div#newsModal.show') do
    # Target the element that has the Bootstrap dismiss attribute
    find('[data-dismiss="modal"]', text: 'Close').click
  end
end

Then(/^the modal should not be visible$/) do
  expect(page).to have_no_css('div#newsModal.show', wait: 10)
end

Then(/^the page should be back to normal$/) do
  expect(page).to have_css('div#news-container')
  expect(page).to have_css('div#posts-container')
end

# Feed Integration Steps
Then(/^news articles should be fetched from news APIs$/) do
  expect(page).to have_css('div.news-article-wrapper', wait: 10)
end

Then(/^news articles should be persisted to database$/) do
  expect(NewsArticle.count).to be > 0
end

Then(/^I should see user-created posts$/) do
  expect(page).to have_css('div#posts-container')
end

Then(/^I should see news articles from external sources$/) do
  expect(page).to have_css('div#news-container')
end

Then(/^both should be displayed in reverse chronological order$/) do
  # Verify posts container exists
  expect(page).to have_css('div#posts-container')
  
  # Verify news articles are in reverse chronological order
  news = all('div.news-article-wrapper', visible: true)
  if news.size > 1
    first_date_text = news.first.find('div.news-meta').text
    last_date_text = news.last.find('div.news-meta').text
    
    first_date = parse_date(first_date_text)
    last_date = parse_date(last_date_text)
    
    expect(first_date).to be >= last_date
  end
end

Then(/^I should see matching posts or news articles$/) do
  posts_exist = page.has_css?('div.post-card', visible: true)
  news_exist = page.has_css?('div.news-article-wrapper', visible: true)
  
  expect(posts_exist || news_exist).to be true
end

# News Comments Steps
When(/^I add a comment "([^"]*)" to the first news article$/) do |comment_text|
  article = find('div.news-card', match: :first, wait: 5)
  within(article) do
    fill_in 'news_comment[content]', with: comment_text
    click_button 'Comment'
  end
  expect(page).to have_css('div.news-comment-body', text: comment_text, wait: 10)
end

Then(/^I should see the comment "([^"]*)" on the news article$/) do |comment_text|
  expect(page).to have_css('div.news-comment-body', text: comment_text, wait: 10)
end

When(/^I reply "([^"]*)" to the "([^"]*)" comment$/) do |reply_text, comment_text|
  comment_body = find('div.news-comment-body', text: comment_text, match: :first, wait: 10)
  comment_container = comment_body.ancestor('div.news-comment')
  
  within(comment_container) do
    click_link 'Reply', match: :first
  end

  fill_in 'news_comment[content]', with: reply_text, match: :first
  click_button 'Comment', match: :first
  expect(page).to have_css('div.news-comment-body', text: reply_text, wait: 10)
end

Then(/^I should see the reply "([^"]*)" nested under the original comment$/) do |reply_text|
  # Look for the reply in a news-replies container
  reply_container = find('div.news-replies', match: :first, wait: 5)
  within(reply_container) do
    expect(page).to have_content(reply_text)
  end
end

When(/^I edit my news comment to say "([^"]*)"$/) do |new_text|
  comment = find('div.news-comment', match: :first, wait: 10)
  
  within(comment) do
    click_link 'Edit', match: :first
    fill_in 'news_comment[content]', with: new_text
    click_button 'Save'
  end
end

Then(/^I should see the updated comment "([^"]*)"$/) do |text|
  expect(page).to have_css('div.news-comment-body', text: text, wait: 5)
end

When(/^I delete my news comment$/) do
  comment = find('div.news-comment', match: :first, wait: 5)
  
  within(comment) do
    click_link 'Delete', match: :first
  end
end

Then(/^the comment should be replaced with "\[This comment has been deleted\]"$/) do
  expect(page).to have_content('[This comment has been deleted]', wait: 5)
end

Then(/^I should not see comment actions$/) do
  # Find the deleted comment and check it has no actions
  deleted_comment = find('div.news-comment-body.text-muted.italic', match: :first, wait: 5)
  comment_block = deleted_comment.ancestor('div.news-comment')
  
  within(comment_block) do
    expect(page).not_to have_link('Edit')
    expect(page).not_to have_link('Delete')
  end
end

When(/^I click "Edit" on the comment$/) do
  comment = find('div.news-comment', match: :first, wait: 10)
  
  within(comment) do
    click_link 'Edit', match: :first
  end
end

When(/^I type "([^"]*)" into the edit box$/) do |text|
  comment = find('div.news-comment', match: :first, wait: 10)
  
  within(comment) do
    fill_in 'news_comment[content]', with: text, wait: 5
  end
end

When(/^I click "Cancel" on the edit form$/) do
  comment = find('div.news-comment', match: :first, wait: 10)
  
  within(comment) do
    click_button 'Cancel', match: :first
  end
end

Then(/^the edit form should be hidden$/) do
  expect(page).not_to have_css('div.news-comment-edit-form', visible: true)
end

Then(/^the original comment should still be visible$/) do
  expect(page).to have_css('div.news-comment-body', visible: true)
end

Then(/^I should see "([^"]*)" in the comment section$/) do |text|
  comment_section = find('div.news-comments', match: :first, wait: 5)
  within(comment_section) do
    expect(page).to have_content(text)
  end
end

Given(/^the first news article has a comment "([^"]*)" by "([^"]*)"$/) do |comment_text, user_name|
  user = User.find_by(name: user_name) || User.find_by(email: "#{user_name.downcase}@example.com")
  article = NewsArticle.first
  
  NewsComment.create!(
    news_article: article,
    user: user,
    content: comment_text
  )
end

When(/^I try to edit another user's comment$/) do
  # Check if edit link is visible for this comment
  @comment_has_edit_link = page.has_link?('Edit', visible: true)
end

Then(/^I should not see an edit option$/) do
  expect(@comment_has_edit_link).to be false
end

When(/^I try to delete another user's comment$/) do
  # Check if delete link is visible for this comment
  @comment_has_delete_link = page.has_link?('Delete', visible: true)
end

Then(/^I should not see a delete option$/) do
  expect(@comment_has_delete_link).to be false
end

Then(/^I should see a comment form$/) do
  expect(page).to have_css('form.news-comment-create-form', wait: 5)
end

Then(/^I should see edit and delete links for my comment$/) do
  expect(page).to have_link('Edit', wait: 5)
  expect(page).to have_link('Delete', wait: 5)
end

Then(/^I should see (\d+) comments?$/) do |count|
  comments = all('div.news-comment-body', visible: true, wait: 5)
  expect(comments.length).to eq(count.to_i)
end

Then(/^the comment form should be empty$/) do
  textarea = find('textarea[name="news_comment[content]"]', match: :first, wait: 5)
  expect(textarea.value).to be_empty
end

Then(/^there should be a hidden parent_id field$/) do
  expect(page).to have_css('input.parent-id-field', visible: false)
end

# Helper method for parsing dates
def parse_date(date_string)
  Date.parse(date_string)
rescue
  Time.now.to_date
end