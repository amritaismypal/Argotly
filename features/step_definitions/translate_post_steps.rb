require 'timeout'

When(/I click the "Translate" button for the post "([^"]*)"/) do |content|
  @original_content = content

  article = find('article.post-card', text: content)
  within(article) do
    find('a.translate').click
  end
end

Then(/I should see "Translating..." for that post/) do
  article = find('article.post-card', text: @original_content)
  within(article) do
    expect(page).to have_content("Translating...", wait: 5)
  end
end

Then(/I should see the translation "([^"]*)" for that post/) do |translation|
  article = find('article.post-card', text: @original_content)
  # Debug: see what's actually in the article
  within(article) do
    puts "=== Article content ==="
    puts page.text
    puts "======================"
  end
  
  within(article) do
    expect(page).to have_no_text("Translating...", wait: 5)
    expect(page).to have_text(translation, wait: 10)
  end
end

Then(/I should still see "([^"]*)" on another post/) do |content|
  expect(page).to have_content(content, wait: 5)
end

Then(/I should see "Error occurred during translation" for that post/) do
  article = find('article.post-card', text: @original_content)
  # Debug: see what's actually in the article
  within(article) do
    puts "=== Article content ==="
    puts page.text
    puts "======================"
  end
  
  within(article) do
    expect(page).to have_no_text("Translating...", wait: 5)
    expect(page).to have_text("Error occurred during translation", wait: 10)
  end
end