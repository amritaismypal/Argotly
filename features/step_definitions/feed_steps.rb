Given(/the following users exist/) do |users_table|
  users_table.hashes.each do |user|
    User.create!(user)
  end
end

Given "the following posts exist:" do |table|
  table.hashes.each do |posts_attributes|
    user = User.find_by(name: posts_attributes['user'])
    language = Language.find_by(name: posts_attributes['language'])
<<<<<<< HEAD

    created_at_time = Time.zone.parse(posts_attributes['created_at'])
=======
    
    created_at_time = Time.parse(posts_attributes['created_at'])
>>>>>>> 5ed2fb0 (Set up Posts DB and logic -> currently there is a timezone issue where the dates of posts are showing one day after when they were actually created)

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
<<<<<<< HEAD
end

When(/I click the "([^"]*)" chip/) do |language|
  find('span.chip', text: language).click
end

Then(/the "([^"]*)" chip should be active/) do |language|
  expect(page).to have_css('span.chip.active', text: language)
end

Then(/the "([^"]*)" chip should not be active/) do |language|
  expect(page).to have_no_css('span.chip.active', text: language)
=======
>>>>>>> 5ed2fb0 (Set up Posts DB and logic -> currently there is a timezone issue where the dates of posts are showing one day after when they were actually created)
end