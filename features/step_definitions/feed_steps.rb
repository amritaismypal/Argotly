Given(/the following users exist/) do |users_table|
  users_table.hashes.each do |user|
    User.create!(user)
  end
end

Given "the following posts exist:" do |table|
  table.hashes.each do |posts_attributes|
    user = User.find_by(name: posts_attributes['user'])
    language = Language.find_by(name: posts_attributes['language'])

    created_at_time = Time.zone.parse(posts_attributes['created_at'])

    Post.create!(
      user_id: user.id,
      language_id: language.id,
      content: posts_attributes['content'],
      created_at: created_at_time,
      updated_at: created_at_time
    )
  end
end

Then(/I should see all the users/) do
  User.all.each do |user|
    step %(I should see "#{user.name}")
  end
end

Then(/I should see "([^"]*)" before "([^"]*)"/) do |name1, name2|
  name1_index = page.body.index(name1)
  name2_index = page.body.index(name2)
  expect(name1_index).to be < name2_index
end


def open_language_dropdown
  find('#languageDropdownButton').click
end

def check_language_checkbox(language_name)
  # Wait until the dropdown is visible
  within('#languageDropdownMenu') do
    label = find('label', text: language_name)
    checkbox = label.find('input[type=checkbox]')
    checkbox.set(true) unless checkbox.checked?
  end
end

When('I open the language dropdown') do
  open_language_dropdown
end

When('I check the language {string}') do |language_name|
  check_language_checkbox(language_name)
end

Then('the language {string} checkbox should be checked') do |language_name|
  open_language_dropdown if page.has_css?('#languageDropdownMenu', visible: false)

  checkbox = find('#languageDropdownMenu .language-label-text', text: language_name)
               .find(:xpath, './preceding-sibling::input[@type="checkbox"]')

  expect(checkbox).to be_checked
end

When("I search feed posts for {string}") do |query|
  within("#posts-search-form") do
    fill_in "query", with: query   
    click_button "Search"
  end
end

When("I press the posts search button") do
  within("#posts-search-form") do
    click_button "Search"
  end
end