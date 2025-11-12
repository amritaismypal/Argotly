require 'timeout'

When(/I click the "Translate" button for the post "([^"]*)"/) do |content|
  @original_content = content
  article = find('article.post-card', text: content)
  within(article) do
    click_link 'Translate'
  end
end

Then(/I should see "Translating..." for that post/) do
  expect(page).to have_content("Translating...", wait: 5)
end

Then(/I should see the translation "([^"]*)" for that post/) do |translation|
  article = find('article.post-card', text: @original_content)

  within(article) do
    # Make sure the element exists (it may be hidden initially)
    result_div = find('.translation-result', visible: :all)

    # Poll the element's textContent using evaluate_script until the expected value appears
    begin
      Timeout.timeout(10) do
        loop do
          # Use evaluate_script to read the DOM node's textContent exactly (avoids some Capybara text quirks)
          current_text = page.evaluate_script('arguments[0].textContent', result_div).to_s.strip
          break if current_text.include?(translation)

          sleep 0.10
          puts "translation poll: #{current_text.inspect}"
        end
      end
    rescue Timeout::Error
      last = page.evaluate_script('arguments[0].textContent', result_div).inspect
      raise "Timed out waiting for translation '#{translation}'. Last .translation-result text: #{last}"
    end
  end
end

